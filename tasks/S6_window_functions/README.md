# Task S6: Window functions

## Goal

Rank, number and run totals across rows without losing them: league tables of members, the oldest book per genre,
the gap between one loan and the next.

## What this session taught

`OVER`, `PARTITION BY` and `ORDER BY` inside a window, `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`, `LAG`, `LEAD`,
aggregates as window functions (running totals), frames (`ROWS BETWEEN`), and filtering on a window result through a
subquery. Repo topic: `window_functions`.

## Core

1. Rank the members by the number of loans they have ever had (`id`, `name`, `loans`, then `loan_rank` with
   `RANK`, `dense` with `DENSE_RANK`, and `row_num` with `ROW_NUMBER` ordered by loans, then id), by loans (most
   first), then id. Members with no loans count 0.
2. Number the books inside each genre, oldest first, ties by id (`genre`, `position`, `title`, `year`), by genre,
   then position.
3. The oldest book in each genre (`genre`, `title`, `year`), by genre.
4. A running total of copies in id order (`id`, `title`, `copies`, `running_copies`).
5. Each book's copies next to the total for its genre, for the genres with more than one book (`genre`, `id`,
   `title`, `copies`, `genre_copies`), by genre, then id.
6. Every loan with the same member's previous borrow date (`member_id`, `id`, `borrowed`, `previous_borrowed`),
   by member, then borrowed date.

## Stretch

1. Split the books into four groups by year, oldest first, ties by id (`quarter`, `title`, `year`), by year, then
   id.
2. The two newest books in each genre (`genre`, `title`, `year`), by genre, then newest first.
3. For members with more than one loan: the days between each loan and the member's previous one
   (`member_id`, `id`, `borrowed`, `days_since_previous`), by member, then borrowed date.
4. A running count of loans in borrowed order, ties by id, with the date of the next loan (`id`, `borrowed`,
   `loans_so_far`, `next_borrowed`).

## Challenge

1. `LAST_VALUE(title) OVER (PARTITION BY genre ORDER BY year)` does not give the newest book per genre. Why not?
   Fix it with a frame.
2. Show each genre's share of all copies as a whole-number percentage, rounded down.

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
py -3.13 tasks/check/check.py S6 -- py -3.13 tasks/run_sql.py tasks/S6_window_functions/starter/core.sql
py -3.13 tasks/check/check.py S6_stretch -- py -3.13 tasks/run_sql.py tasks/S6_window_functions/starter/stretch.sql
```

Swap `starter` for `solution` to check the model answer.

## MySQL and SQLite notes

- Window functions need MySQL 8 or SQLite 3.25 or later. Everything here runs the same on both, apart from
  `DATEDIFF` in Stretch 3 (**MySQL-specific**, added to SQLite by `tasks/run_sql.py`).
- `RANK` and `ROW_NUMBER` are reserved words in MySQL 8, so the aliases are `loan_rank` and `row_num`.
- A window function cannot appear in `WHERE`. Work it out in a subquery (or `WITH`), then filter outside.
- On MySQL, run `tasks/setup_mysql.sql` first (it resets the data), then
  `mysql -u your_user -p --table library < tasks/S6_window_functions/starter/core.sql`. You get the same rows
  without the labels and row counts.
