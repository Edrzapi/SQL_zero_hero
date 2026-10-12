-- ============================================================
-- Task S6: Window functions - starter (Stretch)
-- ============================================================
-- Write your SQL under each exercise, in place of its
-- SELECT 'not implemented' line. The brief is in README.md.
-- SQLite: py -3.13 tasks/run_sql.py tasks/S6_window_functions/starter/stretch.sql
-- MySQL-only function used here (run_sql.py adds it to SQLite):
--   DATEDIFF(later, earlier)
-- ============================================================

USE library;

-- Stretch 1: split the books into four groups by year, oldest first
-- (NTILE), by year, then id.
SELECT 'not implemented' AS todo;

-- Stretch 2: the two newest books in each genre, by genre, then newest first.
SELECT 'not implemented' AS todo;

-- Stretch 3: the members with more than one loan: the days between
-- each loan and that member's previous one, by member, then borrowed date.
SELECT 'not implemented' AS todo;

-- Stretch 4: a running count of loans in borrowed order, with the
-- date of the next loan (LEAD looks forward, so the last loan gets NULL).
SELECT 'not implemented' AS todo;
