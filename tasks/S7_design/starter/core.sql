-- ============================================================
-- Task S7: Design - starter (Core)
-- ============================================================
-- Write your SQL under each exercise, in place of its
-- SELECT 'not implemented' line. The brief is in README.md.
-- SQLite: py -3.13 tasks/run_sql.py tasks/S7_design/starter/core.sql
-- MySQL 8: run tasks/setup_mysql.sql first, and run this file
-- with --force: Core 4 is meant to fail, four times.
--
-- The schema follows the same rules as data/schema.sql: ids come
-- from the data, every rule the database can check is a
-- constraint, and money is whole pence.
-- ============================================================

USE library;

-- Core 1: a loan_policies table holding the rules that S5 wrote as CASE
-- expressions: one row per member type with the loan length in days,
-- the fine per day late in pence, and the most loans allowed at once.
SELECT 'not implemented' AS todo;

-- Core 2: a reservations table (task 10 Challenge 2, used by task 11):
-- a queue of members waiting for a book. A member can be in a book's
-- queue once, and each place in the queue belongs to one member.
SELECT 'not implemented' AS todo;

-- Core 3: Ben Taylor (102) and then Chloe Evans (103) reserve Robinson
-- Crusoe (book 5) on 2026-10-12. Show the queue.
SELECT 'not implemented' AS todo;

-- Core 4: show the constraints at work. Each insert must be rejected,
-- in this order:
--   102 reserves book 5 again              (UNIQUE book and member)
--   member 999 does not exist               (FOREIGN KEY)
--   position 0                              (CHECK)
--   Dev Patel (104) takes place 2 as well   (UNIQUE book and position)
-- Then count the reservations: still 2.
SELECT 'not implemented' AS todo;

-- Core 5: the open loans with their due date, taking the loan length
-- from loan_policies instead of a CASE expression, by id.
-- ADDDATE is MySQL (run_sql.py adds it to SQLite).
SELECT 'not implemented' AS todo;
