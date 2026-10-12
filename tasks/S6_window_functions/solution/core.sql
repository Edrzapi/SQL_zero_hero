-- ============================================================
-- Task S6: Window functions - solution (Core)
-- ============================================================
-- SQLite: py -3.13 tasks/run_sql.py tasks/S6_window_functions/solution/core.sql
-- A window function works across a set of rows but, unlike
-- GROUP BY, keeps every row. Needs MySQL 8 or SQLite 3.25+.
-- ============================================================

USE library;

-- Core 1: rank the members by the number of loans they have ever
-- had, most first, with RANK, DENSE_RANK and ROW_NUMBER, then by id.

-- RANK leaves gaps after a tie, DENSE_RANK does not, ROW_NUMBER never ties.
SELECT
    m.id,
    m.name,
    COUNT(l.id) AS loans,
    RANK()       OVER (ORDER BY COUNT(l.id) DESC)       AS loan_rank,
    DENSE_RANK() OVER (ORDER BY COUNT(l.id) DESC)       AS dense,
    ROW_NUMBER() OVER (ORDER BY COUNT(l.id) DESC, m.id) AS row_num
FROM members m
LEFT JOIN loans l ON l.member_id = m.id
GROUP BY m.id, m.name
ORDER BY loans DESC, m.id;

-- Core 2: number the books inside each genre, oldest first,
-- by genre, then that number.
SELECT
    genre,
    ROW_NUMBER() OVER (PARTITION BY genre ORDER BY year, id) AS position,
    title,
    year
FROM books
ORDER BY genre, position;

-- Core 3: the oldest book in each genre, by genre.

-- A window function cannot go in WHERE, so number the rows in a
-- subquery first, then filter.
SELECT genre, title, year
FROM (
    SELECT
        genre,
        title,
        year,
        ROW_NUMBER() OVER (PARTITION BY genre ORDER BY year, id) AS position
    FROM books
) numbered
WHERE position = 1
ORDER BY genre;

-- Core 4: a running total of copies in id order.
SELECT
    id,
    title,
    copies,
    SUM(copies) OVER (ORDER BY id) AS running_copies
FROM books
ORDER BY id;

-- Core 5: each book's copies next to the total for its genre, for the
-- genres with more than one book, by genre, then id.
SELECT genre, id, title, copies, genre_copies
FROM (
    SELECT
        genre,
        id,
        title,
        copies,
        SUM(copies) OVER (PARTITION BY genre) AS genre_copies,
        COUNT(*)    OVER (PARTITION BY genre) AS genre_books
    FROM books
) totals
WHERE genre_books > 1
ORDER BY genre, id;

-- Core 6: every loan with the same member's previous borrow date
-- (LAG), by member, then borrowed date. The first loan has no
-- previous one, so it shows NULL.
SELECT
    member_id,
    id,
    borrowed,
    LAG(borrowed) OVER (PARTITION BY member_id ORDER BY borrowed, id) AS previous_borrowed
FROM loans
ORDER BY member_id, borrowed, id;
