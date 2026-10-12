-- ============================================================
-- Task S1: SELECT - solution (Core)
-- ============================================================
-- MySQL 8: run tasks/setup_mysql.sql once, then this file.
-- SQLite: py -3.13 tasks/run_sql.py tasks/S1_select/solution/core.sql
-- Every query ends with ORDER BY, so the rows always come back
-- in the same order (without it the database may pick any).
-- ============================================================

USE library;

-- Core 1: every column of every book, by id.
SELECT *
FROM books
ORDER BY id;

-- Core 2: title, author and year of every book, by title A-Z.
SELECT title, author, year
FROM books
ORDER BY title;

-- Core 3: each book's age in 2026 as a calculated column called
-- age, oldest first, then by title.
SELECT
    title,
    year,
    2026 - year AS age
FROM books
ORDER BY year, title;

-- Core 4: the genres, each once, A-Z.
SELECT DISTINCT genre
FROM books
ORDER BY genre;

-- Core 5: the five newest books.
SELECT title, year
FROM books
ORDER BY year DESC, title
LIMIT 5;

-- Core 6: every member, by name, then id (there are two Ben Taylors).
SELECT id, name, type, email
FROM members
ORDER BY name, id;

-- Core 7: the authors, each once, A-Z.
SELECT DISTINCT author
FROM books
ORDER BY author;
