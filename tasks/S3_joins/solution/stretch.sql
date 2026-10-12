-- ============================================================
-- Task S3: Joins - solution (Stretch)
-- ============================================================
-- SQLite: py -3.13 tasks/run_sql.py tasks/S3_joins/solution/stretch.sql
-- ============================================================

USE library;

-- Stretch 1: members who have borrowed a Science Fiction book, each once, by id.
SELECT DISTINCT m.id, m.name
FROM members m
INNER JOIN loans l ON l.member_id = m.id
INNER JOIN books b ON b.id = l.book_id
WHERE b.genre = 'Science Fiction'
ORDER BY m.id;

-- Stretch 2: one list of every person the library knows about:
-- members and authors, with their role, by name, then role. Why is
-- Ben Taylor listed only once?

-- UNION removes duplicate rows, so the two members called Ben Taylor
-- appear once. UNION ALL would keep both.
SELECT name, 'member' AS role FROM members
UNION
SELECT author, 'author' FROM books
ORDER BY name, role;

-- Stretch 3: pairs of open loans held by the same member (a self join
-- on loans), by member id.
SELECT
    m.name,
    a.id AS first_loan,
    b.id AS second_loan
FROM loans a
INNER JOIN loans b ON b.member_id = a.member_id AND b.id > a.id
INNER JOIN members m ON m.id = a.member_id
WHERE a.returned IS NULL
  AND b.returned IS NULL
ORDER BY m.id, a.id, b.id;

-- Stretch 4: every book and every loan of it, including books never
-- borrowed, with the borrower's name, for the Science Fiction shelf,
-- by book id, then loan id.

-- The second join must be a LEFT JOIN too, or the books with no
-- loans drop out again.
SELECT
    b.id,
    b.title,
    l.id AS loan_id,
    m.name
FROM books b
LEFT JOIN loans l ON l.book_id = b.id
LEFT JOIN members m ON m.id = l.member_id
WHERE b.genre = 'Science Fiction'
ORDER BY b.id, l.id;
