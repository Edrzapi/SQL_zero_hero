-- ============================================================
-- Task S5: Subqueries and views - starter (Core)
-- ============================================================
-- Write your SQL under each exercise, in place of its
-- SELECT 'not implemented' line. The brief is in README.md.
-- SQLite: py -3.13 tasks/run_sql.py tasks/S5_subqueries_views/starter/core.sql
--
-- Today is always '2026-10-12', written as a value. Never use
-- CURDATE(): the answers would change every day.
--
-- MySQL-only functions used here (run_sql.py adds them to SQLite):
--   ADDDATE(date, days)    the date that many days later
--   DATEDIFF(later, earlier) the number of days between two dates
-- ============================================================

USE library;

-- Core 1: books with more copies than the average, by id.
-- The inner query works out one number for the outer one to use.
SELECT 'not implemented' AS todo;

-- Core 2: the book or books with the most copies.
SELECT 'not implemented' AS todo;

-- Core 3: members with at least one loan still out, by id (IN).
SELECT 'not implemented' AS todo;

-- Core 4: members with no loan out, by id. NOT EXISTS runs the inner
-- query once per member (a correlated subquery).
SELECT 'not implemented' AS todo;

-- Core 5: every loan with its due date, by id. The loan length comes
-- from the member type: standard 14 days, student 21, staff 28.
SELECT 'not implemented' AS todo;

-- Core 6: save that query as a view called loan_dates, with the fine
-- per day in pence as well (standard 25, student 10, staff 0).
-- Then list the overdue loans on 2026-10-12 from the view, most days
-- late first, then by id, with the days late and the fine in pence.
-- Due today is not late.
SELECT 'not implemented' AS todo;

-- Core 7: loans that came back late, from the view, by id.
SELECT 'not implemented' AS todo;
