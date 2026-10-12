-- ============================================================
-- Task S4: Aggregation - solution (Stretch)
-- ============================================================
-- SQLite: py -3.13 tasks/run_sql.py tasks/S4_aggregation/solution/stretch.sql
-- ============================================================

USE library;

-- Stretch 1: authors with more than one book, by author.
SELECT author, COUNT(*) AS books
FROM books
GROUP BY author
HAVING COUNT(*) > 1
ORDER BY author;

-- Stretch 2: loans per month borrowed, by month. SUBSTR takes the
-- 'YYYY-MM' part (MySQL turns the DATE into text first).
SELECT
    SUBSTR(borrowed, 1, 7) AS month,
    COUNT(*)               AS loans
FROM loans
GROUP BY SUBSTR(borrowed, 1, 7)
ORDER BY month;

-- Stretch 3: for each genre, the number of loans ever and the number
-- of different members who borrowed from it, busiest first, then
-- genre. Genres nobody borrowed from show 0.
SELECT
    b.genre,
    COUNT(l.id)                 AS loans,
    COUNT(DISTINCT l.member_id) AS members
FROM books b
LEFT JOIN loans l ON l.book_id = b.id
GROUP BY b.genre
ORDER BY loans DESC, b.genre;

-- Stretch 4: total length of the print books (pages) and of the
-- audio books (minutes) in one row, using CASE inside SUM.
SELECT
    SUM(CASE WHEN format = 'print' THEN length ELSE 0 END) AS print_pages,
    SUM(CASE WHEN format = 'audio' THEN length ELSE 0 END) AS audio_minutes
FROM books;
