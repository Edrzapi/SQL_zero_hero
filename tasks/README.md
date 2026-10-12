# Tasks: the Library Manager

One set of tasks for every Zero to Hero repo (Python, Java, C#, C++, JavaScript; the SQL repo uses the same schema
and data in its own order). Every language gets the same briefs, the same sample data and the same expected output.
Only the code differs.

There are 12 tasks and a bonus, one for the end of each session. Each task combines everything taught in that
session and builds on the task before, so by the end the learner has one working program, the **Library Manager**:
from a fixed array of ten books to a tested REST API over a SQLite database.

## Core, Stretch and Challenge

Every task has three levels:

- **Core** is for everyone. `expected.txt` is the exact Core output for the sample data, and it is what the checker
  compares.
- **Stretch** is for those who finish early. A solution prints its Stretch output only when asked (see the running
  section below), so its default run always matches `expected.txt`.
- **Challenge** is for the strongest learners or for homework. The solutions cover Core and Stretch only.

## Session to task map: SQL

This repo teaches SQL, so its tasks follow SQL's own order on the Library Manager database instead of tasks 01 to
12. Each SQL task is a set of queries against the same 20 books, 9 members and 12 loans; several give the same
answers as the language tasks (the overdue report of task 09, the queries of task 10, the reservations of task 11).

| # | Task | Session (repo topic) | Language tasks it echoes |
|---|---|---|---|
| S1 | [SELECT](S1_select/README.md) | columns, aliases, DISTINCT, ORDER BY, LIMIT (`basics`, `dql`) | 01, 02 |
| S2 | [Filtering with WHERE](S2_filtering/README.md) | WHERE, AND / OR, IN, BETWEEN, LIKE, IS NULL (`dql`) | 02, 10 |
| S3 | [Joins](S3_joins/README.md) | INNER and LEFT JOIN, self joins, UNION (`joins`) | 09 |
| S4 | [Aggregation](S4_aggregation/README.md) | COUNT, SUM, GROUP BY, HAVING (`aggregation`) | 04, 10 |
| S5 | [Subqueries and views](S5_subqueries_views/README.md) | subqueries, EXISTS, WITH, CASE, dates, views (`subqueries`) | 09 |
| S6 | [Window functions](S6_window_functions/README.md) | ROW_NUMBER, RANK, LAG, running totals (`window_functions`) | - |
| S7 | [Design](S7_design/README.md) | CREATE TABLE, keys, constraints, indexes, normalisation (`datatypes`, `ddl`, `dml`, `normalisation`) | 06, 10, 11 |
| S8 | [Transactions](S8_transactions/README.md) | COMMIT, ROLLBACK, SAVEPOINT (`transactions`) | 09, 10 |

## Choosing tasks: SQL

**5-day course:** S1 and S2, S3 and S4, S5, S6, then S7 and S8.

**3-day course:** S1 to S3, S4 and S5, then S7 and S8, with S6 as homework.

## What is in this folder

```
tasks/
  README.md            this file
  data/                the shared sample data (schema.sql and seed.sql build the database)
  check/               the shared checker
  run_sql.py           runs a task file on SQLite and prints the results
  run_mysql.py         runs a task file on a MySQL 8 server and prints the same layout
  setup_mysql.sql      builds the `library` database on MySQL 8
  S1_select/ ... S8_transactions/
    README.md          the brief
    expected.txt       the exact Core output
    expected_stretch.txt
    starter/           core.sql and stretch.sql: one "not implemented" query per exercise
    solution/          core.sql and stretch.sql: the model answers
```

Each `starter/` holds one "not implemented" query per exercise, and every run starts from a freshly built
database, so a group can start any task without having finished the one before.

## Running and checking: SQL

### Running

The tasks are written for MySQL 8, the database the rest of this repo uses. To run and check them without a
server, `run_sql.py` (Python 3.13, standard library only) builds the database in memory with SQLite, runs a task file
and prints each result as a table under its exercise label. From the repository root:

```
py -3.13 tasks/run_sql.py tasks/S1_select/starter/core.sql
```

The few MySQL-only pieces the tasks use (`START TRANSACTION`, `USE`, and the date functions `ADDDATE`, `DATEDIFF` and
`DAYOFWEEK`) are marked in the files and briefs; `run_sql.py` handles them for SQLite.

On MySQL 8, build the database once per task (it resets the data), then run the file:

```
mysql -u your_user -p < tasks/setup_mysql.sql
mysql -u your_user -p --table library < tasks/S1_select/starter/core.sql
```

Add `--force` for S7 and S8, which contain statements that are meant to fail. `SOURCE` in `setup_mysql.sql` reads
`tasks/data/schema.sql` and `tasks/data/seed.sql` relative to the folder you start `mysql` in, so run it from the
repository root.

Every task file has been run this way on MySQL 8.4.11 (the `mysql:8.4` Docker image, October 2026): each result
matches `expected.txt` and `expected_stretch.txt` row for row, apart from layout: `mysql --table` prints no exercise
labels, no row counts, nothing for `INSERT`, `UPDATE` and `DELETE`, and errors on stderr instead of `Rejected`.

### Checking

```
py -3.13 tasks/check/check.py S1 -- py -3.13 tasks/run_sql.py tasks/S1_select/starter/core.sql
py -3.13 tasks/check/check.py S1_stretch -- py -3.13 tasks/run_sql.py tasks/S1_select/starter/stretch.sql
```

`S1` compares with `S1_select/expected.txt` and `S1_stretch` with `S1_select/expected_stretch.txt`. Exit code 0 is a
pass. Every solution, in PowerShell:

```
foreach ($t in Get-ChildItem tasks -Directory -Filter 'S*_*') {
    $id = $t.Name.Split('_')[0]
    py -3.13 tasks/check/check.py $id -- py -3.13 tasks/run_sql.py "$t/solution/core.sql"
    py -3.13 tasks/check/check.py "${id}_stretch" -- py -3.13 tasks/run_sql.py "$t/solution/stretch.sql"
}
```

### Checking on MySQL

`run_mysql.py` (Python 3.13, standard library only) sends a task file to a real MySQL 8 server and prints the same
layout as `run_sql.py`, so the same checker and the same expected files work. Numbers are printed the Python way
(`2.5000` becomes `2.5`), so only a different value or row order fails. Each run drops and rebuilds the `library`
database from `tasks/data`, so you do not need `setup_mysql.sql` first.

Set `ZTH_MYSQL` to the command that starts the `mysql` client with your login (it runs through the shell; without
it the runner uses plain `mysql`, which is enough when an option file holds your login). In PowerShell:

```
$env:ZTH_MYSQL = "mysql --defaults-extra-file=C:/path/to/my.cnf"
py -3.13 tasks/check/check.py S1 -- py -3.13 tasks/run_mysql.py tasks/S1_select/solution/core.sql
```

With MySQL in a Docker container instead of installed locally:

```
docker run -d --name zth-mysql -e MYSQL_ROOT_PASSWORD=choose-one -p 3307:3306 mysql:8.4
$env:ZTH_MYSQL = "docker exec -i -e MYSQL_PWD=choose-one zth-mysql mysql -uroot"
```

Wait about 20 seconds for the server to start, then run the same `foreach` loop as above with `run_mysql.py` in
place of `run_sql.py`. All 16 solution checks pass on MySQL 8.4.11 as well as on SQLite. Remove the container
afterwards with `docker rm -f zth-mysql`.
