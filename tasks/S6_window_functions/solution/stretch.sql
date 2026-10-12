-- ============================================================
-- Task S6: Window functions - solution (Stretch)
-- ============================================================
-- SQLite: py -3.13 tasks/run_sql.py tasks/S6_window_functions/solution/stretch.sql
-- MySQL-only function used here (run_sql.py adds it to SQLite):
--   DATEDIFF(later, earlier)
-- ============================================================

USE library;

-- Stretch 1: split the books into four groups by year, oldest first
-- (NTILE), by year, then id.
SELECT
    NTILE(4) OVER (ORDER BY year, id) AS quarter,
    title,
    year
FROM books
ORDER BY year, id;

-- Stretch 2: the two newest books in each genre, by genre, then newest first.
SELECT genre, title, year
FROM (
    SELECT
        genre,
        title,
        year,
        ROW_NUMBER() OVER (PARTITION BY genre ORDER BY year DESC, id) AS position
    FROM books
) numbered
WHERE position <= 2
ORDER BY genre, year DESC;

-- Stretch 3: the members with more than one loan: the days between
-- each loan and that member's previous one, by member, then borrowed date.
SELECT member_id, id, borrowed, days_since_previous
FROM (
    SELECT
        member_id,
        id,
        borrowed,
        DATEDIFF(borrowed, LAG(borrowed) OVER (PARTITION BY member_id ORDER BY borrowed, id)) AS days_since_previous,
        COUNT(*) OVER (PARTITION BY member_id) AS member_loans
    FROM loans
) gaps
WHERE member_loans > 1
ORDER BY member_id, borrowed, id;

-- Stretch 4: a running count of loans in borrowed order, with the
-- date of the next loan (LEAD looks forward, so the last loan gets NULL).
SELECT
    id,
    borrowed,
    COUNT(*) OVER (ORDER BY borrowed, id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS loans_so_far,
    LEAD(borrowed) OVER (ORDER BY borrowed, id) AS next_borrowed
FROM loans
ORDER BY borrowed, id;
