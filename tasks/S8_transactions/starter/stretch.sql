-- ============================================================
-- Task S8: Transactions - starter (Stretch)
-- ============================================================
-- Write your SQL under each exercise, in place of its
-- SELECT 'not implemented' line. The brief is in README.md.
-- SQLite: py -3.13 tasks/run_sql.py tasks/S8_transactions/starter/stretch.sql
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
SELECT 'not implemented' AS todo;

-- Stretch 2: a whole borrow in one transaction (task 10 Stretch 1).
-- Ella Brown (105) borrows Small Island (book 15) as loan 14. After the
-- insert, check in SQL that the book's open loans do not exceed its
-- copies and the member's open loans do not exceed the limit for her
-- type. Both checks pass, so commit.
SELECT 'not implemented' AS todo;

-- Stretch 3: Ella Brown then borrows Wolf Hall (book 16) as loan 15.
-- The same check shows 4 loans against a limit of 3, so roll back.
-- The number of loans is unchanged (14).
SELECT 'not implemented' AS todo;

-- Stretch 4: Ben Taylor (102) returns The Martian (book 14) on
-- 2026-10-12 and the fine is worked out from the policy table in the
-- same transaction: days late times the fine per day, in pence.
SELECT 'not implemented' AS todo;
