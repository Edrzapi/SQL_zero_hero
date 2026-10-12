# Task S1: SELECT

## Goal

Start asking the library questions: read whole tables, pick the columns you want, work out new ones and put the rows
in a fixed order.

## What this session taught

`SELECT` and `FROM`, choosing columns, `*`, calculated columns and aliases (`AS`), `DISTINCT`, `ORDER BY` (several
columns, `DESC`) and `LIMIT` / `OFFSET`. Repo topics: `basics`, `dql`.

## Core

Write one query per step in `starter/core.sql`, under its `-- Core N` comment. The names in brackets are the exact
columns (and aliases) the expected output uses.

1. Every column of every book, by id (`SELECT *`).
2. Every book's title, author and year (`title`, `author`, `year`), by title A-Z.
3. Every book's title, year and its age in 2026 (`title`, `year`, `age`), oldest first, then by title.
4. The genres, each once (`genre`), A-Z.
5. The five newest books (`title`, `year`), newest first, then by title.
6. Every member (`id`, `name`, `type`, `email`), by name, then id. There are two Ben Taylors.
7. The authors, each once (`author`), A-Z.

## Stretch

In `starter/stretch.sql`:

1. The second page of titles A-Z, five to a page (`id`, `title`).
2. Every book's length with its unit, `pages` for print and ebooks and `minutes` for audio books, for example
   `432 pages` (`id`, `title`, `format`, `size`), by id. Use `CONCAT` and `CASE`.
3. Every genre and format pair that exists, each once (`genre`, `format`), by genre, then format.
4. The three oldest books as one column in the form `Emma by Jane Austen (1815)` (`book`), oldest first.

## Challenge

1. List the titles A-Z, but file a leading `The ` under the next word, so `The Hobbit` sorts under H. Show the title
   as stored.
2. Write two sentences in a comment: why is `SELECT *` fine for exploring but a bad idea in application code?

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
py -3.13 tasks/check/check.py S1 -- py -3.13 tasks/run_sql.py tasks/S1_select/starter/core.sql
py -3.13 tasks/check/check.py S1_stretch -- py -3.13 tasks/run_sql.py tasks/S1_select/starter/stretch.sql
```

Swap `starter` for `solution` to check the model answer.

## MySQL and SQLite notes

- Everything in this task is standard SQL and runs the same on MySQL 8 and SQLite. `CONCAT` needs SQLite 3.44 or
  later (Python 3.13 ships 3.50).
- Text order: MySQL sorts with its collation (case-insensitive by default), SQLite compares character codes. The
  sample data sorts the same way in both.
- On MySQL, run `tasks/setup_mysql.sql` first (it resets the data), then
  `mysql -u your_user -p --table library < tasks/S1_select/starter/core.sql`. You get the same rows
  without the labels and row counts.
