-- ============================================================
-- Task S8: Transactions - solution (Stretch)
-- ============================================================
-- SQLite: py -3.13 tasks/run_sql.py tasks/S8_transactions/solution/stretch.sql
-- This file starts from the sample data again (12 loans), not
-- from the end of core.sql.
--
-- MySQL-only syntax used here (run_sql.py handles it for SQLite):
--   START TRANSACTION, ADDDATE, DATEDIFF
-- ============================================================

USE library;

-- From task S7 Core 1: the loan_policies table.
DROP TABLE IF EXISTS loan_policies;

CREATE TABLE loan_policies (
    type          VARCHAR(10) NOT NULL PRIMARY KEY CHECK (type IN ('standard', 'student', 'staff')),
    loan_days     INTEGER     NOT NULL CHECK (loan_days > 0),
    fine_per_day  INTEGER     NOT NULL CHECK (fine_per_day >= 0),
    max_loans     INTEGER     NOT NULL CHECK (max_loans > 0)
);

INSERT INTO loan_policies (type, loan_days, fine_per_day, max_loans) VALUES
    ('standard', 14, 25, 3),
    ('student', 21, 10, 5),
    ('staff', 28, 0, 10);

-- Stretch 1: savepoints. Femi Adeyemi (106) borrows The Remains of the
-- Day (book 17) as loan 13, a savepoint is set, then Never Let Me Go
-- (book 18) as loan 14. Roll back to the savepoint and commit: only
-- loan 13 is kept. Show Femi's open loans.
START TRANSACTION;

INSERT INTO loans (id, book_id, member_id, borrowed, returned)
VALUES (13, 17, 106, '2026-10-12', NULL);

SAVEPOINT first_borrow;

INSERT INTO loans (id, book_id, member_id, borrowed, returned)
VALUES (14, 18, 106, '2026-10-12', NULL);

ROLLBACK TO SAVEPOINT first_borrow;

COMMIT;

SELECT id, book_id, borrowed
FROM loans
WHERE member_id = 106 AND returned IS NULL
ORDER BY id;

-- Stretch 2: a whole borrow in one transaction (task 10 Stretch 1).
-- Ella Brown (105) borrows Small Island (book 15) as loan 14. After the
-- insert, check in SQL that the book's open loans do not exceed its
-- copies and the member's open loans do not exceed the limit for her
-- type. Both checks pass, so commit.
START TRANSACTION;

INSERT INTO loans (id, book_id, member_id, borrowed, returned)
VALUES (14, 15, 105, '2026-10-12', NULL);

SELECT
    (SELECT COUNT(*) FROM loans WHERE book_id = 15 AND returned IS NULL)   AS book_out,
    (SELECT copies FROM books WHERE id = 15)                               AS copies,
    (SELECT COUNT(*) FROM loans WHERE member_id = 105 AND returned IS NULL) AS member_out,
    (SELECT p.max_loans
     FROM members m INNER JOIN loan_policies p ON p.type = m.type
     WHERE m.id = 105)                                                     AS max_loans;

COMMIT;

-- Stretch 3: Ella Brown then borrows Wolf Hall (book 16) as loan 15.
-- The same check shows 4 loans against a limit of 3, so roll back.
-- The number of loans is unchanged (14).
START TRANSACTION;

INSERT INTO loans (id, book_id, member_id, borrowed, returned)
VALUES (15, 16, 105, '2026-10-12', NULL);

SELECT
    (SELECT COUNT(*) FROM loans WHERE book_id = 16 AND returned IS NULL)   AS book_out,
    (SELECT copies FROM books WHERE id = 16)                               AS copies,
    (SELECT COUNT(*) FROM loans WHERE member_id = 105 AND returned IS NULL) AS member_out,
    (SELECT p.max_loans
     FROM members m INNER JOIN loan_policies p ON p.type = m.type
     WHERE m.id = 105)                                                     AS max_loans;

ROLLBACK;

SELECT COUNT(*) AS loans FROM loans;

-- Stretch 4: Ben Taylor (102) returns The Martian (book 14) on
-- 2026-10-12 and the fine is worked out from the policy table in the
-- same transaction: days late times the fine per day, in pence.
START TRANSACTION;

UPDATE loans
SET returned = '2026-10-12'
WHERE member_id = 102
  AND book_id = 14
  AND returned IS NULL;

SELECT
    l.id,
    l.borrowed,
    ADDDATE(l.borrowed, p.loan_days) AS due,
    l.returned,
    DATEDIFF(l.returned, ADDDATE(l.borrowed, p.loan_days))                  AS days_late,
    DATEDIFF(l.returned, ADDDATE(l.borrowed, p.loan_days)) * p.fine_per_day AS fine_pence
FROM loans l
INNER JOIN members m ON m.id = l.member_id
INNER JOIN loan_policies p ON p.type = m.type
WHERE l.member_id = 102 AND l.book_id = 14;

COMMIT;
