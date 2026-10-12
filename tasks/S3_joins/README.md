# Task S3: Joins

## Goal

Put the tables back together: which member has which book, who has nothing out, which books nobody has borrowed.

## What this session taught

`INNER JOIN` and `LEFT JOIN` on keys, table aliases, conditions in `ON` versus `WHERE`, finding rows with no match
(`IS NULL` after a `LEFT JOIN`), self joins and `UNION`. Repo topic: `joins`.

## Core

1. Every loan with the book title and the member's name (`id`, `title`, `name`, `borrowed`, `returned`), by loan
   id.
2. The loans still out, with the member type (`id`, `title`, `name`, `type`, `borrowed`), by borrowed date, then
   loan id.
3. Every member with the id of each loan they still have out, including members with none, who show `NULL`
   (`id`, `name`, `loan_id`), by member id, then loan id.
4. Books that have never been borrowed (`id`, `title`), by id.
5. Everyone who has borrowed Pride and Prejudice (`name`, `borrowed`, `returned`), by borrowed date.
6. Members who share a name, each pair once (`name`, `first_id`, `second_id`). Join `members` to itself.

## Stretch

1. Members who have borrowed a Science Fiction book, each once (`id`, `name`), by id.
2. One list of every person the library knows about: members and authors, with their role (`name`, `role`, where
   role is `member` or `author`), by name, then role. Why is Ben Taylor listed only once?
3. Pairs of open loans held by the same member (`name`, `first_loan`, `second_loan`). Join `loans` to itself.
4. Every Science Fiction book with each loan of it and the borrower's name, including books never borrowed
   (`id`, `title`, `loan_id`, `name`), by book id, then loan id.

## Challenge

1. Rewrite Core 4 with a `RIGHT JOIN`. MySQL has no `FULL OUTER JOIN`: show how to get one with `UNION`.
2. Join `loans` to `members` on the name instead of the id and explain in a comment what goes wrong.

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
py -3.13 tasks/check/check.py S3 -- py -3.13 tasks/run_sql.py tasks/S3_joins/starter/core.sql
py -3.13 tasks/check/check.py S3_stretch -- py -3.13 tasks/run_sql.py tasks/S3_joins/starter/stretch.sql
```

Swap `starter` for `solution` to check the model answer.

## MySQL and SQLite notes

- Everything in this task runs the same on MySQL 8 and SQLite.
- Put a condition on the right-hand table of a `LEFT JOIN` in `ON`. In `WHERE` it removes the unmatched rows and
  turns the join back into an `INNER JOIN`.
- On MySQL, run `tasks/setup_mysql.sql` first (it resets the data), then
  `mysql -u your_user -p --table library < tasks/S3_joins/starter/core.sql`. You get the same rows
  without the labels and row counts.
