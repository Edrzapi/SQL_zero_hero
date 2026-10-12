-- ============================================================
-- Task S2: Filtering with WHERE - solution (Stretch)
-- ============================================================
-- SQLite: py -3.13 tasks/run_sql.py tasks/S2_filtering/solution/stretch.sql
-- ============================================================

USE library;

-- Stretch 1: loans returned during September 2026, by id.
SELECT id, book_id, member_id, borrowed, returned
FROM loans
WHERE returned BETWEEN '2026-09-01' AND '2026-09-30'
ORDER BY id;

-- Stretch 2: titles starting with "The " that are not Science Fiction,
-- by title.
SELECT title, genre
FROM books
WHERE title LIKE 'The %'
  AND genre <> 'Science Fiction'
ORDER BY title;

-- Stretch 3: audio books over 10 hours (600 minutes) or ebooks under
-- 200 pages, by id.

-- The brackets matter: AND is worked out before OR.
SELECT id, title, format, length
FROM books
WHERE (format = 'audio' AND length > 600)
   OR (format = 'ebook' AND length < 200)
ORDER BY id;

-- Stretch 4: search the titles for the task 10 text x' OR '1'='1,
-- typed into the query as a value. It must find nothing.

-- Each quote inside the string is doubled, so it stays data.
SELECT id, title
FROM books
WHERE LOWER(title) LIKE '%x'' or ''1''=''1%'
ORDER BY id;

-- Stretch 5: loans that were out on 2026-09-30: borrowed on or before
-- that day and either still out or returned after it, by id.
SELECT id, book_id, member_id, borrowed, returned
FROM loans
WHERE borrowed <= '2026-09-30'
  AND (returned IS NULL OR returned > '2026-09-30')
ORDER BY id;
