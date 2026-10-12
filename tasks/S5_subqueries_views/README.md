# Task S5: Subqueries and views

## Goal

Answer questions in two steps: work something out in an inner query, then use it. Then save the loans with their
due dates as a view and produce the overdue report from task 09 in SQL.

## What this session taught

Subqueries in `WHERE` (single value, `IN`, `EXISTS` / `NOT EXISTS`), correlated subqueries, subqueries in
`SELECT`, common table expressions (`WITH`), `CASE`, date arithmetic, and views (`CREATE VIEW`). Repo topic:
`subqueries`.

## Core

1. Books with more copies than the average (`id`, `title`, `copies`), by id.
2. The book or books with the most copies (`id`, `title`, `copies`), by id.
3. Members with at least one loan still out (`id`, `name`), by id. Use `IN`.
4. Members with no loan out (`id`, `name`), by id. Use `NOT EXISTS`.
5. Every loan with its due date (`id`, `title`, `name`, `type`, `borrowed`, `due`), by loan id. The loan days
   come from the member type with `CASE` (see the loan rules below).
6. Save the Core 5 query as a view called `loan_dates`, with the columns `id`, `book_id`, `member_id`, `title`,
   `name`, `type`, `borrowed`, `returned`, `due` and `fine_per_day` (pence). Then, from the view, list the loans
   overdue on 2026-10-12 (`id`, `title`, `name`, `type`, `due`, `days_late`, `fine_pence`), most days late first,
   then by id. This is the task 09 overdue report: 5 loans.
7. From the view, the loans that came back late (`id`, `title`, `name`, `due`, `returned`, `days_late`,
   `fine_pence`), by id.

## Stretch

`starter/stretch.sql` starts by creating the `loan_dates` view, so these work even if Core is not finished.

1. The fines totals in one row, in pence: on overdue loans and on late returns (`overdue_pence`,
   `late_return_pence`). One subquery per column. (Task 09: 525 and 90.)
2. Open loans due in the next 7 days, 2026-10-12 to 2026-10-19 inclusive (`id`, `title`, `name`, `due`), by due
   date, then id. (Task 09 Stretch 2.)
3. The library is closed on Sundays: loans due on a Sunday and the Monday they move to (`id`, `title`, `due`,
   `moves_to`), by id. (Task 09 Stretch 1.)
4. The member or members with the most loans out (`id`, `name`, `open_loans`), using `WITH`.
5. Each Science Fiction book with the date it was last borrowed, `NULL` if never (`id`, `title`,
   `last_borrowed`), by id. Use a correlated subquery in `SELECT`.

## Challenge

1. Rewrite Core 3 as a `JOIN` and as `EXISTS`. Which reads best? Which could return a member twice?
2. Cap every fine at 500 pence (task 09 Challenge 1). Where should the cap live so every query gets it?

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
py -3.13 tasks/check/check.py S5 -- py -3.13 tasks/run_sql.py tasks/S5_subqueries_views/starter/core.sql
py -3.13 tasks/check/check.py S5_stretch -- py -3.13 tasks/run_sql.py tasks/S5_subqueries_views/starter/stretch.sql
```

Swap `starter` for `solution` to check the model answer.

## MySQL and SQLite notes

- Today is the value `'2026-10-12'`, never `CURDATE()`, so the answers do not change from day to day.
- **MySQL-specific:** `ADDDATE(date, days)`, `DATEDIFF(later, earlier)` and `DAYOFWEEK(date)` (1 is Sunday) are
  MySQL functions. SQLite has none of them; `tasks/run_sql.py` adds all three so the same file runs on both. In
  plain SQLite you would write `date(borrowed, '+14 days')`, `julianday(a) - julianday(b)` and
  `strftime('%w', d)` (0 is Sunday).
- MySQL has `CREATE OR REPLACE VIEW`; SQLite does not. `DROP VIEW IF EXISTS` then `CREATE VIEW` works in both.
- On MySQL, run `tasks/setup_mysql.sql` first (it resets the data), then
  `mysql -u your_user -p --table library < tasks/S5_subqueries_views/starter/core.sql`. You get the same rows
  without the labels and row counts.
