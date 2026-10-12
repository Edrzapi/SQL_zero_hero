-- ============================================================
-- Task S8: Transactions - starter (Core)
-- ============================================================
-- Write your SQL under each exercise, in place of its
-- SELECT 'not implemented' line. The brief is in README.md.
-- SQLite: py -3.13 tasks/run_sql.py tasks/S8_transactions/starter/core.sql
-- MySQL 8: run tasks/setup_mysql.sql first, and run this file
-- with --force: Core 4 has one statement that is meant to fail.
--
-- Both databases start in autocommit mode: every statement is
-- its own transaction. START TRANSACTION (MySQL; run_sql.py turns
-- it into BEGIN for SQLite) groups the next statements until
-- COMMIT keeps them or ROLLBACK throws them away.
-- ============================================================

USE library;

-- Core 1: Ella Brown (105) borrows Small Island (book 15) on 2026-10-12
-- as loan 13, inside a transaction that commits. Show the new loan.
SELECT 'not implemented' AS todo;

-- Core 2: Amira Khan (101) borrows Wolf Hall (book 16) as loan 14,
-- then the transaction is rolled back. Count the loans inside the
-- transaction and again after it: the loan has gone.
SELECT 'not implemented' AS todo;

-- Core 3: Ben Taylor (102) returns The Martian (book 14) on 2026-10-12.
-- Show his loan of it afterwards.
SELECT 'not implemented' AS todo;

-- Core 4: an error does not end a transaction. Inside one transaction,
-- borrow book 99 (there is none: the foreign key rejects it), then
-- Wolf Hall for Amira Khan as loan 14 (accepted). Roll back, because
-- half a job is worse than none, and count the loans: still 13.
SELECT 'not implemented' AS todo;

-- Core 5: a borrow that only happens when a copy is free, in one
-- statement: INSERT ... SELECT inserts nothing when the WHERE finds
-- no row. The new id is the highest loan id plus 1.
-- Amira Khan tries The Hobbit (book 3, no copies): 0 rows.
-- Then Wolf Hall (book 16, 2 copies): 1 row. Show the new loan.
SELECT 'not implemented' AS todo;
