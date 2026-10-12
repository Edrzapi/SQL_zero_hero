-- ============================================================
-- Task S1: SELECT - solution (Stretch)
-- ============================================================
-- SQLite: py -3.13 tasks/run_sql.py tasks/S1_select/solution/stretch.sql
-- ============================================================

USE library;

-- Stretch 1: the second page of titles A-Z, five to a page.
-- OFFSET skips the first page.
SELECT id, title
FROM books
ORDER BY title
LIMIT 5 OFFSET 5;

-- Stretch 2: the length with its unit: pages for print and ebooks,
-- minutes for audio books, by id.
SELECT
    id,
    title,
    format,
    CONCAT(length, ' ', CASE format WHEN 'audio' THEN 'minutes' ELSE 'pages' END) AS size
FROM books
ORDER BY id;

-- Stretch 3: every genre and format pair that exists, each once.
SELECT DISTINCT genre, format
FROM books
ORDER BY genre, format;

-- Stretch 4: the three oldest books as one column, for example
-- "Dune by Frank Herbert (1965)".
SELECT CONCAT(title, ' by ', author, ' (', year, ')') AS book
FROM books
ORDER BY year, title
LIMIT 3;
