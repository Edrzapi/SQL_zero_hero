# ============================================================
# run_mysql.py - run a task's .sql file on MySQL 8 and print the
# results the way run_sql.py does
# ============================================================
# run_sql.py checks the tasks on SQLite. This runner sends the same
# file to a real MySQL 8 server instead and prints the same layout,
# so the same checker and the same expected.txt files work:
#
#   py -3.13 tasks/check/check.py S1 -- py -3.13 tasks/run_mysql.py tasks/S1_select/solution/core.sql
#
# It needs the mysql command-line client and a MySQL 8 server.
# Set ZTH_MYSQL to the command that starts the client with your
# user and password (it is run through the shell), for example
#
#   PowerShell:  $env:ZTH_MYSQL = "mysql --defaults-extra-file=C:/path/to/my.cnf"
#   Docker:      $env:ZTH_MYSQL = "docker exec -i -e MYSQL_PWD=secret your-container mysql -uroot"
#
# Without ZTH_MYSQL it runs plain "mysql" (enough when an option
# file such as ~/.my.cnf or %APPDATA%/MySQL/.mylogin.cnf holds
# your login).
#
# WARNING: every run drops and rebuilds the `library` database from
# data/schema.sql and data/seed.sql, like tasks/setup_mysql.sql.
#
# What it does:
#   1. builds one script: the database setup, then each statement
#      of your file followed by a marker query that reports how
#      many rows the statement changed and whether it failed
#   2. runs it in one mysql session (so transactions work) with
#      --batch --force
#   3. prints every result under its exercise label, like run_sql.py
#
# Numbers are printed the way Python prints them (2.5000 becomes
# 2.5), so a formatting difference between MySQL and SQLite does not
# count, but a different value does.
# Standard library only.
# ============================================================

import os
import re
import subprocess
import sys
from pathlib import Path

from run_sql import DATA, LABEL, statements, strip_comments, table

MARKER = "zth_marker_5e1f"
INTEGER = re.compile(r"^-?\d+$")
DECIMAL = re.compile(r"^-?\d+\.\d+(?:e[+-]?\d+)?$", re.IGNORECASE)
ESCAPES = {"\\t": "\t", "\\n": "\n", "\\\\": "\\", "\\0": "\0"}


def marker(index: int) -> str:
    return f"SELECT {index} AS {MARKER}, ROW_COUNT() AS zth_rows, @@error_count AS zth_errors;"


def build(path: Path) -> tuple[str, list[tuple[str, str]]]:
    """The script for mysql, and (label, body) for each statement sent."""
    parts = [
        "DROP DATABASE IF EXISTS library;",
        "CREATE DATABASE library;",
        "USE library;",
        (DATA / "schema.sql").read_text(encoding="utf-8"),
        (DATA / "seed.sql").read_text(encoding="utf-8"),
        marker(-1),
    ]
    sent: list[tuple[str, str]] = []
    label = ""
    for sql in statements(path.read_text(encoding="utf-8")):
        for line in sql.splitlines():
            match = LABEL.match(line)
            if match:
                label = " ".join(match.group(1).split())
        body = strip_comments(sql)
        if not body:
            continue
        parts.append(body + ";")
        parts.append(marker(len(sent)))
        sent.append((label, body))
    return "\n".join(parts) + "\n", sent


def value(cell: str) -> object:
    """A batch-mode cell as the Python value SQLite would have given."""
    if cell == "NULL":
        return None
    if INTEGER.match(cell) and (cell.lstrip("-") == "0" or not cell.lstrip("-").startswith("0")):
        return int(cell)
    if DECIMAL.match(cell):
        return float(cell)
    return re.sub(r"\\[tn0\\]", lambda m: ESCAPES[m.group(0)], cell)


def parse(output: str) -> dict[int, tuple[list[str], int, int]]:
    """Statement index -> (its own output lines, rows changed, errors)."""
    results: dict[int, tuple[list[str], int, int]] = {}
    pending: list[str] = []
    lines = output.replace("\r\n", "\n").split("\n")
    i = 0
    while i < len(lines):
        if lines[i].split("\t")[0] == MARKER and i + 1 < len(lines):
            index, rows, errors = (int(x) for x in lines[i + 1].split("\t"))
            results[index] = (pending, rows, errors)
            pending = []
            i += 2
            continue
        if lines[i] != "":
            pending.append(lines[i])
        i += 1
    return results


def main(argv: list[str]) -> int:
    if len(argv) != 1:
        print("usage: run_mysql.py FILE.sql", file=sys.stderr)
        return 2
    sys.stdout.reconfigure(encoding="utf-8")  # type: ignore[union-attr]
    script, sent = build(Path(argv[0]))
    command = os.environ.get("ZTH_MYSQL", "mysql")
    command += " --batch --force --column-type-info --default-character-set=utf8mb4"
    done = subprocess.run(command, shell=True, input=script.encode("utf-8"),
                          stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    sys.stderr.write(done.stderr.decode("utf-8", errors="replace"))
    results = parse(done.stdout.decode("utf-8", errors="replace"))
    if -1 not in results or results[-1][2]:
        print("run_mysql.py: could not build the library database (is ZTH_MYSQL right?)", file=sys.stderr)
        return 1

    printed = ""
    for index, (label, body) in enumerate(sent):
        if index not in results:
            print(f"run_mysql.py: no result for statement {index + 1}", file=sys.stderr)
            return 1
        lines, rows, errors = results[index]
        output: list[str]
        if errors:
            output = ["Rejected"]
        elif lines:
            headers = lines[0].split("\t")
            output = table(headers, [tuple(value(cell) for cell in line.split("\t")) for line in lines[1:]])
        elif body.split(None, 1)[0].upper() in ("INSERT", "UPDATE", "DELETE"):
            output = [f"{rows} {'row' if rows == 1 else 'rows'} affected"]
        else:
            output = []
        if not output or (not label and output != ["Rejected"]):
            continue  # setup before the first exercise only speaks up if it fails
        if label != printed:
            if printed:
                print()
            print(label)
            printed = label
        for line in output:
            print(line)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
