# Task S4: Aggregation

## Goal

Summarise the library: totals, counts per group and the groups that stand out. Several of these are the task 10
queries every language runs.

## What this session taught

`COUNT`, `SUM`, `MIN`, `MAX`, `AVG`, `GROUP BY`, `HAVING` (and how it differs from `WHERE`), `COUNT(*)` versus
`COUNT(column)` and `COUNT(DISTINCT ...)`, and counting with `CASE`. Repo topic: `aggregation`.

## Core

1. The whole catalogue in one row: the number of books, total copies, the oldest and the newest year (`books`,
   `copies`, `oldest`, `newest`).
2. Books per genre (`genre`, `books`), A-Z by genre. (Task 10, query 1.)
3. Books and total copies per format (`format`, `books`, `copies`), by format.
4. Genres with more than two books (`genre`, `books`), by genre.
5. Books with nothing on the shelf: copies minus open loans is 0 (`id`, `title`, `copies`, `on_loan`,
   `available`), by id. Use `LEFT JOIN`, `GROUP BY` and `HAVING`. (Task 10, query 2.)
6. Open loans per member, including members with none (`id`, `name`, `open_loans`), by member id. (Task 10,
   query 4.)
7. Loans per member type: all loans and the ones still out (`type`, `loans`, `still_out`), by type.

## Stretch

1. Authors with more than one book (`author`, `books`), by author.
2. Loans per month borrowed (`month` as `YYYY-MM`, `loans`), by month.
3. For each genre, the number of loans ever and the number of different members who borrowed from it, including
   genres nobody borrowed from (`genre`, `loans`, `members`), busiest first, then by genre.
4. In one row: the total pages of the print books and the total minutes of the audio books (`print_pages`,
   `audio_minutes`).

## Challenge

1. List each genre with its titles in one column, A-Z, separated by commas. MySQL has
   `GROUP_CONCAT(title ORDER BY title SEPARATOR ', ')`; SQLite writes it `group_concat(title, ', ' ORDER BY title)`.
2. Why does `COUNT(*)` give a different answer from `COUNT(returned)` on `loans`? Explain in a comment.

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
py -3.13 tasks/check/check.py S4 -- py -3.13 tasks/run_sql.py tasks/S4_aggregation/starter/core.sql
py -3.13 tasks/check/check.py S4_stretch -- py -3.13 tasks/run_sql.py tasks/S4_aggregation/starter/stretch.sql
```

Swap `starter` for `solution` to check the model answer.

## MySQL and SQLite notes

- Everything in Core and Stretch runs the same on MySQL 8 and SQLite. `GROUP_CONCAT` (Challenge) is spelt
  differently.
- MySQL 8 refuses a column in `SELECT` that is neither grouped nor inside an aggregate (`ONLY_FULL_GROUP_BY`).
  SQLite allows it and picks a value. List every plain column in `GROUP BY`.
- `AVG` returns a decimal in MySQL (`1.9500`) and a floating-point number in SQLite (`1.95`), so the expected
  output avoids printing it.
- On MySQL, run `tasks/setup_mysql.sql` first (it resets the data), then
  `mysql -u your_user -p --table library < tasks/S4_aggregation/starter/core.sql`. You get the same rows
  without the labels and row counts.
