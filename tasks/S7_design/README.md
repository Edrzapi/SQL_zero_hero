# Task S7: Design

## Goal

Change the database itself: move the loan rules out of `CASE` expressions into a table, add the reservations queue
that task 11 needs, and let constraints refuse bad data.

## What this session taught

`CREATE TABLE`, data types, `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE` (on one column and on a pair), `CHECK`,
`NOT NULL`, `CREATE INDEX`, `INSERT ... SELECT`, `UPDATE` and `DELETE`, and normalisation (a lookup table instead of
repeated text). Repo topics: `datatypes`, `ddl`, `dml`, `normalisation`.

## Core

1. Create `loan_policies`: `type` (primary key, one of `standard`, `student`, `staff`), `loan_days` (more than 0),
   `fine_per_day` (pence, 0 or more), `max_loans` (more than 0), all `NOT NULL`. Insert the three rules below and
   show the table (`SELECT *`, by type).
2. Create `reservations` (task 10 Challenge 2): `id` (primary key), `book_id` and `member_id` (foreign keys),
   `position` (more than 0), `created` (DATE), all `NOT NULL`. A member can be in a book's queue only once, and
   each place in a book's queue belongs to one member.
3. Ben Taylor (102) and then Chloe Evans (103) reserve Robinson Crusoe (book 5) on 2026-10-12, as reservations 1
   and 2 in places 1 and 2. Show the queue (`position`, `name`, `title`, `created`), by book, then position.
4. Show the constraints at work. Each of these inserts (as reservation 3) must be rejected, in this order: 102
   reserves book 5 again; member 999 reserves book 5; 104 reserves book 5 in place 0; 104 reserves book 5 in place
   2. Then count the reservations (`reservations`): still 2.
5. The open loans with their due date, taking the loan days from `loan_policies` instead of `CASE` (`id`, `name`,
   `type`, `borrowed`, `due`), by loan id.

## Stretch

`starter/stretch.sql` starts with the Core 1 to 3 tables and rows.

1. Add an index on `loans(member_id)` (task 10 Stretch 2) and list Ella Brown's (105) loans (`id`, `book_id`,
   `borrowed`, `returned`), by id. Explain in a comment which queries the index helps.
2. Every member's open loans against the limit for their type (`id`, `name`, `type`, `open_loans`, `max_loans`,
   `can_borrow`), by id.
3. Normalise the genres: create `genres` (`id` primary key, `name` unique), fill it from `books` with ids 1 to 9
   A-Z in one `INSERT ... SELECT` (hint: `ROW_NUMBER`), then count the books per genre (`id`, `name`, `books`), by
   id.
4. Ben Taylor (102) cancels his reservation for book 5: delete it, move everyone behind him up one place, and show
   the queue (`position`, `name`, `created`), by position.

## Challenge

1. With three people queued, `UPDATE reservations SET position = position - 1` can break the `UNIQUE` rule half
   way through on MySQL. Why, and how does `ORDER BY` in the `UPDATE` (MySQL only) help?
2. `CHECK (type IN (...))`, MySQL's `ENUM`, or a foreign key to `loan_policies`: compare the three ways to limit
   `members.type` in a comment.

Loan rules (the same as task 06 in every language):

| Member type | Loan days | Fine per day late | Most loans at once |
|---|---|---|---|
| `standard` | 14 | 25p | 3 |
| `student` | 21 | 10p | 5 |
| `staff` | 28 | 0p | 10 |

The due date is `borrowed` plus the loan days. Days late: `returned - due` for a returned loan, `today - due` for an
open one, never less than 0; due today is not late. Fines are whole pence.

## Data contract

`tasks/data/schema.sql`, loaded with `tasks/data/seed.sql` (the same data as the CSV files used by every language):

| Table | Columns |
|---|---|
| `books` | `id` INTEGER primary key, `title` VARCHAR(100), `author` VARCHAR(100), `year` INTEGER (1450 to 2100), `genre` VARCHAR(50), `copies` INTEGER (0 or more), `format` VARCHAR(10) (`print`, `ebook`, `audio`), `length` INTEGER (pages, or minutes for audio) |
| `members` | `id` INTEGER primary key, `name` VARCHAR(100), `email` VARCHAR(100) unique, `type` VARCHAR(10) (`standard`, `student`, `staff`), `joined` DATE |
| `loans` | `id` INTEGER primary key, `book_id` INTEGER (references books), `member_id` INTEGER (references members), `borrowed` DATE, `returned` DATE or NULL while the book is out |

20 books, 9 members, 12 loans (8 still out). Today is always `2026-10-12`.

## Output format

`expected.txt` (Core) and `expected_stretch.txt` (Stretch) are the exact output of `tasks/run_sql.py`:

- the exercise label (`Core 1`), taken from the last `-- Core N` / `-- Stretch N` comment above the query
- each result as a table in the style of `mysql --table`: numbers on the right, text on the left, `NULL` for
  missing values, then `(N rows)` (`(1 row)`)
- `N rows affected` after an `INSERT`, `UPDATE` or `DELETE`, and `Rejected` when the database refuses a statement
- a blank line between exercises

The column names, the row order and every value must match. Always finish with `ORDER BY`: without it the database
may return the rows in any order.

## How to check

From the repository root:

```
py -3.13 tasks/check/check.py S7 -- py -3.13 tasks/run_sql.py tasks/S7_design/starter/core.sql
py -3.13 tasks/check/check.py S7_stretch -- py -3.13 tasks/run_sql.py tasks/S7_design/starter/stretch.sql
```

Swap `starter` for `solution` to check the model answer.

## MySQL and SQLite notes

- `CREATE TABLE` with `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `CHECK` and `CREATE INDEX` runs the same on both.
  MySQL enforces `CHECK` from 8.0.16. SQLite enforces foreign keys only after `PRAGMA foreign_keys = ON`
  (`tasks/run_sql.py` does this).
- Ids come from the data, never `AUTO_INCREMENT` (MySQL) or `AUTOINCREMENT` (SQLite), so every database has the
  same rows.
- A rejected statement shows as `Rejected`. The database's own message goes to stderr; it is worded differently in
  MySQL and SQLite.
- **MySQL-specific:** `ADDDATE` in Core 5 (added to SQLite by `tasks/run_sql.py`). Removing an index is
  `DROP INDEX name ON table` in MySQL and `DROP INDEX name` in SQLite.
- On MySQL, run `tasks/setup_mysql.sql` first (it resets the data), then
  `mysql -u your_user -p --table --force library < tasks/S7_design/starter/core.sql`. You get the same rows
  without the labels and row counts. `--force` carries on past the statements that are meant to fail.
