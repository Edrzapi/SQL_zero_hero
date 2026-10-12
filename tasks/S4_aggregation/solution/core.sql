-- ============================================================
-- Task S4: Aggregation - solution (Core)
-- ============================================================
-- SQLite: py -3.13 tasks/run_sql.py tasks/S4_aggregation/solution/core.sql
-- Every column in the SELECT is either inside an aggregate or
-- listed in GROUP BY. MySQL 8 refuses anything else by default
-- (ONLY_FULL_GROUP_BY).
-- ============================================================

USE library;

-- Core 1: the whole catalogue in one row: number of books, total
-- copies, oldest and newest year.
SELECT
    COUNT(*)    AS books,
    SUM(copies) AS copies,
    MIN(year)   AS oldest,
    MAX(year)   AS newest
FROM books;

-- Core 2: books per genre, A-Z by genre (task 10, query 1).
SELECT genre, COUNT(*) AS books
FROM books
GROUP BY genre
ORDER BY genre;

-- Core 3: books and total copies per format, by format.
SELECT
    format,
    COUNT(*)    AS books,
    SUM(copies) AS copies
FROM books
GROUP BY format
ORDER BY format;

-- Core 4: genres with more than two books, by genre.
-- WHERE filters rows before grouping, HAVING filters the groups.
SELECT genre, COUNT(*) AS books
FROM books
GROUP BY genre
HAVING COUNT(*) > 2
ORDER BY genre;

-- Core 5: books with nothing on the shelf: copies minus open loans is 0,
-- by id (task 10, query 2).

-- COUNT(l.id) counts only matched loans, so a book with no open loans
-- counts 0. COUNT(*) would count the unmatched row and give 1.
SELECT
    b.id,
    b.title,
    b.copies,
    COUNT(l.id)            AS on_loan,
    b.copies - COUNT(l.id) AS available
FROM books b
LEFT JOIN loans l ON l.book_id = b.id AND l.returned IS NULL
GROUP BY b.id, b.title, b.copies
HAVING b.copies - COUNT(l.id) = 0
ORDER BY b.id;

-- Core 6: open loans per member, including members with none,
-- by member id (task 10, query 4).
SELECT
    m.id,
    m.name,
    COUNT(l.id) AS open_loans
FROM members m
LEFT JOIN loans l ON l.member_id = m.id AND l.returned IS NULL
GROUP BY m.id, m.name
ORDER BY m.id;

-- Core 7: loans per member type: all loans and the ones still out,
-- by type.

-- CASE inside SUM counts only the rows that match.
SELECT
    m.type,
    COUNT(*) AS loans,
    SUM(CASE WHEN l.returned IS NULL THEN 1 ELSE 0 END) AS still_out
FROM loans l
INNER JOIN members m ON m.id = l.member_id
GROUP BY m.type
ORDER BY m.type;
