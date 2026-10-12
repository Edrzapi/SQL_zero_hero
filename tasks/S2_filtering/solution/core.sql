-- ============================================================
-- Task S2: Filtering with WHERE - solution (Core)
-- ============================================================
-- SQLite: py -3.13 tasks/run_sql.py tasks/S2_filtering/solution/core.sql
-- Dates are compared as 'YYYY-MM-DD' text in SQLite and as DATE
-- in MySQL. Both give the same answer for dates written that way.
-- ============================================================

USE library;

-- Core 1: books with no copies on the shelf list, by id.
SELECT id, title, copies
FROM books
WHERE copies = 0
ORDER BY id;

-- Core 2: books published before 1950, oldest first.
SELECT title, year
FROM books
WHERE year < 1950
ORDER BY year, title;

-- Core 3: Science Fiction books in print, by id.
SELECT id, title, year
FROM books
WHERE genre = 'Science Fiction'
  AND format = 'print'
ORDER BY id;

-- Core 4: books from the 20th century (1900 to 1999 inclusive),
-- by year. BETWEEN includes both ends.
SELECT title, year
FROM books
WHERE year BETWEEN 1900 AND 1999
ORDER BY year, title;

-- Core 5: titles containing "the" anywhere, in any case, by id.
-- LOWER makes the search case-insensitive in every database.
SELECT id, title, year
FROM books
WHERE LOWER(title) LIKE '%the%'
ORDER BY id;

-- Core 6: books by Jane Austen, George Orwell or H. G. Wells,
-- by author, then title.
SELECT author, title
FROM books
WHERE author IN ('Jane Austen', 'George Orwell', 'H. G. Wells')
ORDER BY author, title;

-- Core 7: loans not yet returned, by id.

-- NULL is not a value, so "= NULL" never matches: use IS NULL.
SELECT id, book_id, member_id, borrowed
FROM loans
WHERE returned IS NULL
ORDER BY id;

-- Core 8: students and staff who joined before 2025, by joined date.
SELECT name, type, joined
FROM members
WHERE type IN ('student', 'staff')
  AND joined < '2025-01-01'
ORDER BY joined, id;
