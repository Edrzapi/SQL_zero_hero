-- ============================================================
-- Task S5: Subqueries and views - solution (Stretch)
-- ============================================================
-- SQLite: py -3.13 tasks/run_sql.py tasks/S5_subqueries_views/solution/stretch.sql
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
SELECT
    (SELECT SUM(DATEDIFF('2026-10-12', due) * fine_per_day)
     FROM loan_dates
     WHERE returned IS NULL AND due < '2026-10-12') AS overdue_pence,
    (SELECT SUM(DATEDIFF(returned, due) * fine_per_day)
     FROM loan_dates
     WHERE returned > due)                           AS late_return_pence;

-- Stretch 2: open loans due in the next 7 days (2026-10-12 to
-- 2026-10-19 inclusive), by due date, then id.
SELECT id, title, name, due
FROM loan_dates
WHERE returned IS NULL
  AND due BETWEEN '2026-10-12' AND ADDDATE('2026-10-12', 7)
ORDER BY due, id;

-- Stretch 3: the library is closed on Sundays. Loans due on a Sunday
-- and the Monday they move to, by id.
SELECT
    id,
    title,
    due,
    ADDDATE(due, 1) AS moves_to
FROM loan_dates
WHERE DAYOFWEEK(due) = 1
ORDER BY id;

-- Stretch 4: the member or members with the most loans out, using a
-- common table expression (WITH) as a named subquery.
WITH open_counts AS (
    SELECT member_id, COUNT(*) AS open_loans
    FROM loans
    WHERE returned IS NULL
    GROUP BY member_id
)
SELECT m.id, m.name, o.open_loans
FROM open_counts o
INNER JOIN members m ON m.id = o.member_id
WHERE o.open_loans = (SELECT MAX(open_loans) FROM open_counts)
ORDER BY m.id;

-- Stretch 5: each Science Fiction book with the date it was last
-- borrowed (NULL if never), from a correlated subquery, by id.
SELECT
    b.id,
    b.title,
    (SELECT MAX(l.borrowed) FROM loans l WHERE l.book_id = b.id) AS last_borrowed
FROM books b
WHERE b.genre = 'Science Fiction'
ORDER BY b.id;
