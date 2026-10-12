-- ============================================================
-- Task S6: Window functions - starter (Core)
-- ============================================================
-- Write your SQL under each exercise, in place of its
-- SELECT 'not implemented' line. The brief is in README.md.
-- SQLite: py -3.13 tasks/run_sql.py tasks/S6_window_functions/starter/core.sql
-- A window function works across a set of rows but, unlike
-- GROUP BY, keeps every row. Needs MySQL 8 or SQLite 3.25+.
-- ============================================================

USE library;

-- Core 1: rank the members by the number of loans they have ever
-- had, most first, with RANK, DENSE_RANK and ROW_NUMBER, then by id.
SELECT 'not implemented' AS todo;

-- Core 2: number the books inside each genre, oldest first,
-- by genre, then that number.
SELECT 'not implemented' AS todo;

-- Core 3: the oldest book in each genre, by genre.
SELECT 'not implemented' AS todo;

-- Core 4: a running total of copies in id order.
SELECT 'not implemented' AS todo;

-- Core 5: each book's copies next to the total for its genre, for the
-- genres with more than one book, by genre, then id.
SELECT 'not implemented' AS todo;

-- Core 6: every loan with the same member's previous borrow date
-- (LAG), by member, then borrowed date. The first loan has no
-- previous one, so it shows NULL.
SELECT 'not implemented' AS todo;
