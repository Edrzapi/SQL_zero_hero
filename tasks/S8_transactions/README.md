# Task S8: Transactions

## Goal

Make borrowing safe: group the steps of a borrow or a return so they all happen or none do, and undo a borrow that
breaks the rules (task 10 Stretch 1, in SQL).

## What this session taught

Autocommit, `START TRANSACTION`, `COMMIT`, `ROLLBACK`, `SAVEPOINT` and `ROLLBACK TO SAVEPOINT`, what happens to a
transaction when one statement fails, ACID, and making an `INSERT` conditional with `INSERT ... SELECT ... WHERE`.
Repo topics: `transactions`, `dml`.

## Core

1. Ella Brown (105) borrows Small Island (book 15) on 2026-10-12 as loan 13, inside a transaction that commits.
   Show the new loan (`SELECT *`).
2. Amira Khan (101) borrows Wolf Hall (book 16) as loan 14, then the transaction is rolled back. Count the loans
   (`loans`) inside the transaction and again after it: 14, then 13.
3. Ben Taylor (102) returns The Martian (book 14) on 2026-10-12 in a transaction. Show his loan of it
   (`SELECT *`).
4. Inside one transaction: borrow book 99 for 101 as loan 14 (rejected: there is no book 99), then Wolf Hall for
   101 as loan 14 (accepted). Roll back, and count the loans (`loans`): still 13.
5. A borrow that only happens when a copy is free, in one `INSERT ... SELECT` (new id = highest loan id plus 1).
   Amira Khan tries The Hobbit (book 3, no copies): 0 rows. Then Wolf Hall (book 16): 1 row. Show the newest loan
   (`SELECT *`).

## Stretch

`starter/stretch.sql` starts from the sample data again (12 loans) and creates the `loan_policies` table from S7.

1. Femi Adeyemi (106) borrows The Remains of the Day (book 17) as loan 13, then a savepoint, then Never Let Me Go
   (book 18) as loan 14. Roll back to the savepoint and commit. Show Femi's open loans (`id`, `book_id`,
   `borrowed`), by id: loans 7 and 13.
2. A whole borrow in one transaction (task 10 Stretch 1): Ella Brown (105) borrows Small Island (book 15) as loan
   14. After the insert, check in one query that the book's open loans do not exceed its copies and Ella's open
   loans do not exceed her limit (`book_out`, `copies`, `member_out`, `max_loans`). Both pass: commit.
3. Ella then borrows Wolf Hall (book 16) as loan 15. The same check shows 4 loans against a limit of 3: roll back,
   and count the loans (`loans`): 14. (Task 09: `Ella Brown already has 3 loans (limit 3)`.)
4. Ben Taylor (102) returns The Martian (book 14) on 2026-10-12 and, in the same transaction, the fine is worked
   out from `loan_policies` (`id`, `borrowed`, `due`, `returned`, `days_late`, `fine_pence`). (Task 09: 60
   pence.)

## Challenge

1. **MySQL only:** wrap the Stretch 2 borrow in a stored procedure that decides for itself: `COMMIT` when the checks
   pass, otherwise `ROLLBACK` and `SIGNAL` an error with the task 07 message.
2. **MySQL only:** open two connections. Both start a transaction and read that Robinson Crusoe (book 5, one copy)
   has a free copy, then both borrow it. Show the problem, then fix it with `SELECT ... FOR UPDATE`.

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
py -3.13 tasks/check/check.py S8 -- py -3.13 tasks/run_sql.py tasks/S8_transactions/starter/core.sql
py -3.13 tasks/check/check.py S8_stretch -- py -3.13 tasks/run_sql.py tasks/S8_transactions/starter/stretch.sql
```

Swap `starter` for `solution` to check the model answer.

## MySQL and SQLite notes

- Both databases start in autocommit mode: each statement is its own transaction until `START TRANSACTION`.
- **MySQL-specific:** `START TRANSACTION`. SQLite spells it `BEGIN` (MySQL accepts `BEGIN` too, outside stored
  programs); `tasks/run_sql.py` turns one into the other. `ADDDATE` and `DATEDIFF` in Stretch 4 are MySQL functions
  that the runner adds to SQLite.
- `SAVEPOINT`, `ROLLBACK TO SAVEPOINT` and `RELEASE SAVEPOINT` are the same in both.
- A statement that breaks a constraint is undone on its own; the transaction stays open in both databases, and you
  decide whether to commit or roll back.
- Plain SQL cannot choose between `COMMIT` and `ROLLBACK` by itself: you read the check and decide. A stored
  procedure (MySQL, Challenge 1) or the program (task 10 in every language) can.
- On MySQL, run `tasks/setup_mysql.sql` first (it resets the data), then
  `mysql -u your_user -p --table --force library < tasks/S8_transactions/starter/core.sql`. You get the same rows
  without the labels and row counts. `--force` carries on past the statements that are meant to fail.
