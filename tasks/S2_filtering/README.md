# Task S2: Filtering with WHERE

## Goal

Find exactly the rows you need: books that match a rule, loans still out, members of a certain kind.

## What this session taught

`WHERE` with comparison operators, `AND`, `OR`, `NOT` and brackets, `IN`, `BETWEEN`, `LIKE` with `%` and `_`,
`IS NULL` / `IS NOT NULL`, and comparing dates. Repo topic: `dql`.

## Core

Write one query per step in `starter/core.sql`. The names in brackets are the exact columns the expected output uses.

1. Books with no copies (`id`, `title`, `copies`), by id.
2. Books published before 1950 (`title`, `year`), oldest first, then by title.
3. Science Fiction books in print format (`id`, `title`, `year`), by id.
4. Books from 1900 to 1999 inclusive (`title`, `year`), by year, then title. Use `BETWEEN`.
5. Titles containing `the` anywhere, in any case (`id`, `title`, `year`), by id. 8 books.
6. Books by Jane Austen, George Orwell or H. G. Wells (`author`, `title`), by author, then title. Use `IN`.
7. Loans not yet returned (`id`, `book_id`, `member_id`, `borrowed`), by id.
8. Students and staff who joined before 2025 (`name`, `type`, `joined`), by joined date.

## Stretch

1. Loans returned during September 2026 (`id`, `book_id`, `member_id`, `borrowed`, `returned`), by id.
2. Titles starting with `The ` that are not Science Fiction (`title`, `genre`), by title.
3. Audio books longer than 10 hours (600 minutes) or ebooks under 200 pages (`id`, `title`, `format`, `length`), by
   id. Mind the brackets.
4. Search the titles for the text `x' OR '1'='1` (the task 10 search), written into the query as a string value
   (`id`, `title`). It must find nothing.
5. Loans that were out on 2026-09-30: borrowed on or before that day, and either still out or returned after it
   (`id`, `book_id`, `member_id`, `borrowed`, `returned`), by id.

## Challenge

1. `WHERE returned <> '2026-09-12'` does not return the loans still out. Explain why in a comment and fix it.
2. How would you find a title that contains a real `%` or `_` character? Look up `ESCAPE`.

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
py -3.13 tasks/check/check.py S2 -- py -3.13 tasks/run_sql.py tasks/S2_filtering/starter/core.sql
py -3.13 tasks/check/check.py S2_stretch -- py -3.13 tasks/run_sql.py tasks/S2_filtering/starter/stretch.sql
```

Swap `starter` for `solution` to check the model answer.

## MySQL and SQLite notes

- Everything in this task runs the same on MySQL 8 and SQLite.
- `LIKE` ignores case for plain letters in both (MySQL through its default collation), but `LOWER(title)` makes the
  intention clear and works everywhere.
- Dates: MySQL stores `DATE`, SQLite stores the text `YYYY-MM-DD`. Comparing with `'2026-09-30'` works in both.
- A quote inside a string is written twice: `'x'' OR ''1''=''1'`. In programs, use parameters instead (task 10).
- On MySQL, run `tasks/setup_mysql.sql` first (it resets the data), then
  `mysql -u your_user -p --table library < tasks/S2_filtering/starter/core.sql`. You get the same rows
  without the labels and row counts.
