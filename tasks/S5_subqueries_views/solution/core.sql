-- ============================================================
-- Task S5: Subqueries and views - solution (Core)
-- ============================================================
-- SQLite: py -3.13 tasks/run_sql.py tasks/S5_subqueries_views/solution/core.sql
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
SELECT id, title, copies
FROM books
WHERE copies > (SELECT AVG(copies) FROM books)
ORDER BY id;

-- Core 2: the book or books with the most copies.
SELECT id, title, copies
FROM books
WHERE copies = (SELECT MAX(copies) FROM books)
ORDER BY id;

-- Core 3: members with at least one loan still out, by id (IN).
SELECT id, name
FROM members
WHERE id IN (SELECT member_id FROM loans WHERE returned IS NULL)
ORDER BY id;

-- Core 4: members with no loan out, by id. NOT EXISTS runs the inner
-- query once per member (a correlated subquery).
SELECT m.id, m.name
FROM members m
WHERE NOT EXISTS (
    SELECT 1
    FROM loans l
    WHERE l.member_id = m.id
      AND l.returned IS NULL
)
ORDER BY m.id;

-- Core 5: every loan with its due date, by id. The loan length comes
-- from the member type: standard 14 days, student 21, staff 28.
SELECT
    l.id,
    b.title,
    m.name,
    m.type,
    l.borrowed,
    ADDDATE(l.borrowed, CASE m.type WHEN 'standard' THEN 14 WHEN 'student' THEN 21 ELSE 28 END) AS due
FROM loans l
INNER JOIN books b ON b.id = l.book_id
INNER JOIN members m ON m.id = l.member_id
ORDER BY l.id;

-- Core 6: save that query as a view called loan_dates, with the fine
-- per day in pence as well (standard 25, student 10, staff 0).
-- Then list the overdue loans on 2026-10-12 from the view, most days
-- late first, then by id, with the days late and the fine in pence.
-- Due today is not late.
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

SELECT
    id,
    title,
    name,
    type,
    due,
    DATEDIFF('2026-10-12', due)                AS days_late,
    DATEDIFF('2026-10-12', due) * fine_per_day AS fine_pence
FROM loan_dates
WHERE returned IS NULL
  AND due < '2026-10-12'
ORDER BY days_late DESC, id;

-- Core 7: loans that came back late, from the view, by id.
SELECT
    id,
    title,
    name,
    due,
    returned,
    DATEDIFF(returned, due)                AS days_late,
    DATEDIFF(returned, due) * fine_per_day AS fine_pence
FROM loan_dates
WHERE returned > due
ORDER BY id;
