-- ============================================================
-- Task S8: Transactions - solution (Core)
-- ============================================================
-- SQLite: py -3.13 tasks/run_sql.py tasks/S8_transactions/solution/core.sql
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
START TRANSACTION;

INSERT INTO loans (id, book_id, member_id, borrowed, returned)
VALUES (13, 15, 105, '2026-10-12', NULL);

COMMIT;

SELECT * FROM loans WHERE id = 13;

-- Core 2: Amira Khan (101) borrows Wolf Hall (book 16) as loan 14,
-- then the transaction is rolled back. Count the loans inside the
-- transaction and again after it: the loan has gone.
START TRANSACTION;

INSERT INTO loans (id, book_id, member_id, borrowed, returned)
VALUES (14, 16, 101, '2026-10-12', NULL);

SELECT COUNT(*) AS loans FROM loans;

ROLLBACK;

SELECT COUNT(*) AS loans FROM loans;

-- Core 3: Ben Taylor (102) returns The Martian (book 14) on 2026-10-12.
-- Show his loan of it afterwards.
START TRANSACTION;

UPDATE loans
SET returned = '2026-10-12'
WHERE member_id = 102
  AND book_id = 14
  AND returned IS NULL;

COMMIT;

SELECT * FROM loans WHERE member_id = 102 AND book_id = 14;

-- Core 4: an error does not end a transaction. Inside one transaction,
-- borrow book 99 (there is none: the foreign key rejects it), then
-- Wolf Hall for Amira Khan as loan 14 (accepted). Roll back, because
-- half a job is worse than none, and count the loans: still 13.
START TRANSACTION;

INSERT INTO loans (id, book_id, member_id, borrowed, returned)
VALUES (14, 99, 101, '2026-10-12', NULL);

INSERT INTO loans (id, book_id, member_id, borrowed, returned)
VALUES (14, 16, 101, '2026-10-12', NULL);

ROLLBACK;

SELECT COUNT(*) AS loans FROM loans;

-- Core 5: a borrow that only happens when a copy is free, in one
-- statement: INSERT ... SELECT inserts nothing when the WHERE finds
-- no row. The new id is the highest loan id plus 1.
-- Amira Khan tries The Hobbit (book 3, no copies): 0 rows.
-- Then Wolf Hall (book 16, 2 copies): 1 row. Show the new loan.
INSERT INTO loans (id, book_id, member_id, borrowed, returned)
SELECT (SELECT MAX(id) FROM loans) + 1, b.id, 101, '2026-10-12', NULL
FROM books b
WHERE b.id = 3
  AND b.copies > (SELECT COUNT(*) FROM loans l WHERE l.book_id = b.id AND l.returned IS NULL);

INSERT INTO loans (id, book_id, member_id, borrowed, returned)
SELECT (SELECT MAX(id) FROM loans) + 1, b.id, 101, '2026-10-12', NULL
FROM books b
WHERE b.id = 16
  AND b.copies > (SELECT COUNT(*) FROM loans l WHERE l.book_id = b.id AND l.returned IS NULL);

SELECT * FROM loans WHERE id = (SELECT MAX(id) FROM loans);
