-- ============================================================
-- Task S5: Subqueries and views - starter (Stretch)
-- ============================================================
-- Write your SQL under each exercise, in place of its
-- SELECT 'not implemented' line. The brief is in README.md.
-- SQLite: py -3.13 tasks/run_sql.py tasks/S5_subqueries_views/starter/stretch.sql
--
-- MySQL-only functions used here (run_sql.py adds them to SQLite):
--   ADDDATE, DATEDIFF, and DAYOFWEEK(date): 1 for Sunday ... 7 for Saturday
-- ============================================================

USE library;

-- The loan_dates view from Core 6 (every file starts from a fresh database).
DROP VIEW IF EXISTS loan_dates;

CREATE VIEW loan_dates AS
SELECT
    l.id,
    l.book_id,
    l.member_id,
    b.title,
    m.name,
    m.type,
    l.borrowed,
    l.returned,
    ADDDATE(l.borrowed, CASE m.type WHEN 'standard' THEN 14 WHEN 'student' THEN 21 ELSE 28 END) AS due,
    CASE m.type WHEN 'standard' THEN 25 WHEN 'student' THEN 10 ELSE 0 END AS fine_per_day
FROM loans l
INNER JOIN books b ON b.id = l.book_id
INNER JOIN members m ON m.id = l.member_id;

-- Stretch 1: the fines totals in one row, in pence: on overdue loans
-- (still out on 2026-10-12) and on late returns. One scalar subquery
-- per column.
SELECT 'not implemented' AS todo;

-- Stretch 2: open loans due in the next 7 days (2026-10-12 to
-- 2026-10-19 inclusive), by due date, then id.
SELECT 'not implemented' AS todo;

-- Stretch 3: the library is closed on Sundays. Loans due on a Sunday
-- and the Monday they move to, by id.
SELECT 'not implemented' AS todo;

-- Stretch 4: the member or members with the most loans out, using a
-- common table expression (WITH) as a named subquery.
SELECT 'not implemented' AS todo;

-- Stretch 5: each Science Fiction book with the date it was last
-- borrowed (NULL if never), from a correlated subquery, by id.
SELECT 'not implemented' AS todo;
