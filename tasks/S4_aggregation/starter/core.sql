-- ============================================================
-- Task S4: Aggregation - starter (Core)
-- ============================================================
-- Write your SQL under each exercise, in place of its
-- SELECT 'not implemented' line. The brief is in README.md.
-- SQLite: py -3.13 tasks/run_sql.py tasks/S4_aggregation/starter/core.sql
-- Every column in the SELECT is either inside an aggregate or
-- listed in GROUP BY. MySQL 8 refuses anything else by default
-- (ONLY_FULL_GROUP_BY).
-- ============================================================

USE library;

-- Core 1: the whole catalogue in one row: number of books, total
-- copies, oldest and newest year.
SELECT 'not implemented' AS todo;

-- Core 2: books per genre, A-Z by genre (task 10, query 1).
SELECT 'not implemented' AS todo;

-- Core 3: books and total copies per format, by format.
SELECT 'not implemented' AS todo;

-- Core 4: genres with more than two books, by genre.
-- WHERE filters rows before grouping, HAVING filters the groups.
SELECT 'not implemented' AS todo;

-- Core 5: books with nothing on the shelf: copies minus open loans is 0,
-- by id (task 10, query 2).
SELECT 'not implemented' AS todo;

-- Core 6: open loans per member, including members with none,
-- by member id (task 10, query 4).
SELECT 'not implemented' AS todo;

-- Core 7: loans per member type: all loans and the ones still out,
-- by type.
SELECT 'not implemented' AS todo;
