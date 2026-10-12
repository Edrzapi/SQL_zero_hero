# ============================================================
# run_sql.py - run a task's .sql file on SQLite and print the results
# ============================================================
# The SQL tasks are written for MySQL 8. This runner lets you (and
# the checker) run the same files without a MySQL server:
#
#   py -3.13 tasks/run_sql.py tasks/S1_select/solution/core.sql
#   py -3.13 tasks/check/check.py S1 -- py -3.13 tasks/run_sql.py tasks/S1_select/solution/core.sql
#
# What it does:
#   1. creates a fresh in-memory SQLite database, switches on
#      foreign keys and runs data/schema.sql and data/seed.sql
#   2. runs your file one statement at a time
#   3. prints every result as a table, under the exercise it
#      belongs to (the last "-- Core N", "-- Stretch N" or
#      "-- Challenge N" comment before the statement)
#
# INSERT, UPDATE and DELETE print how many rows they changed.
# Statements before the first label are setup and print nothing
# unless they fail.
# A statement the database refuses prints "Rejected" and the run
# carries on (like mysql --force); the database's own message goes
# to stderr, because SQLite and MySQL word it differently.
#
# MySQL-only syntax the runner translates for SQLite (the task files
# mark every place they use it):
#   USE name              ignored (SQLite has one database per file)
#   START TRANSACTION     run as BEGIN
#   ADDDATE(d, n)         the date n days after d
#   DATEDIFF(a, b)        the number of days from b to a
#   DAYOFWEEK(d)          1 for Sunday, 2 for Monday ... 7 for Saturday
#
# Standard library only. Needs SQLite 3.44 or later (CONCAT); Python
# 3.13 on Windows ships 3.50.
# ============================================================

import re
import sqlite3
import sys
from datetime import date, timedelta
from pathlib import Path

TASKS = Path(__file__).resolve().parent
DATA = TASKS / "data"

LABEL = re.compile(r"^\s*--\s*((?:Core|Stretch|Challenge)\s+\d+)\b")
USE = re.compile(r"^USE\s+\w+$", re.IGNORECASE)
START = re.compile(r"^START\s+TRANSACTION$", re.IGNORECASE)


# ------------------------------------------------------------
# MySQL date functions, added to SQLite
# ------------------------------------------------------------

def add_date(day: str | None, days: int | None) -> str | None:
    if day is None or days is None:
        return None
    return (date.fromisoformat(day) + timedelta(days=days)).isoformat()


def date_diff(later: str | None, earlier: str | None) -> int | None:
    if later is None or earlier is None:
        return None
    return (date.fromisoformat(later) - date.fromisoformat(earlier)).days


def day_of_week(day: str | None) -> int | None:
    if day is None:
        return None
    return date.fromisoformat(day).isoweekday() % 7 + 1  # Sunday 1 ... Saturday 7


def connect() -> sqlite3.Connection:
    conn = sqlite3.connect(":memory:", isolation_level=None)  # we send BEGIN / COMMIT ourselves
    conn.create_function("ADDDATE", 2, add_date, deterministic=True)
    conn.create_function("DATEDIFF", 2, date_diff, deterministic=True)
    conn.create_function("DAYOFWEEK", 1, day_of_week, deterministic=True)
    conn.execute("PRAGMA foreign_keys = ON")
    conn.executescript((DATA / "schema.sql").read_text(encoding="utf-8"))
    conn.executescript((DATA / "seed.sql").read_text(encoding="utf-8"))
    return conn


# ------------------------------------------------------------
# Splitting a file into statements
# ------------------------------------------------------------

def statements(text: str) -> list[str]:
    """Cut on semicolons, but only where SQLite agrees the statement
    is complete (so a ; inside a string or comment does not count)."""
    found: list[str] = []
    buffer = ""
    for piece in text.split(";"):
        buffer += piece + ";"
        if sqlite3.complete_statement(buffer):
            found.append(buffer)
            buffer = ""
    if buffer.strip(" \t\r\n;"):
        found.append(buffer)  # the last statement had no semicolon
    return found


def strip_comments(sql: str) -> str:
    lines = [line for line in sql.splitlines() if not line.strip().startswith("--")]
    return "\n".join(lines).strip().rstrip(";").strip()


# ------------------------------------------------------------
# Printing results like mysql --table
# ------------------------------------------------------------

def show(value: object) -> str:
    if value is None:
        return "NULL"
    return str(value)


def table(headers: list[str], rows: list[tuple[object, ...]]) -> list[str]:
    cells = [[show(value) for value in row] for row in rows]
    widths = [len(name) for name in headers]
    for row in cells:
        widths = [max(width, len(cell)) for width, cell in zip(widths, row)]
    border = "+" + "+".join("-" * (width + 2) for width in widths) + "+"
    # Numbers line up on the right, text on the left. NULL follows the
    # rest of its column.
    numeric = []
    for i in range(len(headers)):
        values = [row[i] for row in rows if row[i] is not None]
        numeric.append(bool(values) and all(isinstance(value, (int, float)) for value in values))
    lines = [border, "| " + " | ".join(name.ljust(width) for name, width in zip(headers, widths)) + " |", border]
    for row in cells:
        parts = [cell.rjust(width) if number else cell.ljust(width)
                 for cell, width, number in zip(row, widths, numeric)]
        lines.append("| " + " | ".join(parts) + " |")
    if rows:
        lines.append(border)
    lines.append(f"({len(rows)} {'row' if len(rows) == 1 else 'rows'})")
    return lines


# ------------------------------------------------------------
# Running a file
# ------------------------------------------------------------

def run(path: Path) -> None:
    conn = connect()
    label = ""
    printed = ""
    for sql in statements(path.read_text(encoding="utf-8")):
        for line in sql.splitlines():
            match = LABEL.match(line)
            if match:
                label = " ".join(match.group(1).split())
        body = strip_comments(sql)
        if not body or USE.match(body):
            continue
        if START.match(body):
            body = "BEGIN"
        output: list[str]
        try:
            cursor = conn.execute(body)
            if cursor.description is not None:
                headers = [column[0] for column in cursor.description]
                output = table(headers, cursor.fetchall())
            elif body.split(None, 1)[0].upper() in ("INSERT", "UPDATE", "DELETE"):
                changed = cursor.rowcount
                output = [f"{changed} {'row' if changed == 1 else 'rows'} affected"]
            else:
                output = []
        except sqlite3.Error as error:
            print(f"{label or 'statement'}: {error}", file=sys.stderr)
            output = ["Rejected"]
        if not output or (not label and output != ["Rejected"]):
            continue  # setup before the first exercise only speaks up if it fails
        if label != printed:
            if printed:
                print()  # a blank line between exercises
            print(label)
            printed = label
        for line in output:
            print(line)


def main(argv: list[str]) -> int:
    if len(argv) != 1:
        print("usage: run_sql.py FILE.sql", file=sys.stderr)
        return 2
    sys.stdout.reconfigure(encoding="utf-8")  # type: ignore[union-attr]
    run(Path(argv[0]))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
