-- ============================================================
-- Task S3: Joins - solution (Core)
-- ============================================================
-- SQLite: py -3.13 tasks/run_sql.py tasks/S3_joins/solution/core.sql
-- Short table aliases (b, m, l) keep the column names readable.
-- ============================================================

USE library;

-- Core 1: every loan with the book title and the member's name, by loan id.
SELECT
    l.id,
    b.title,
    m.name,
    l.borrowed,
    l.returned
FROM loans l
INNER JOIN books b ON b.id = l.book_id
INNER JOIN members m ON m.id = l.member_id
ORDER BY l.id;

-- Core 2: the loans still out, with the member type, by borrowed date,
-- then loan id.
SELECT
    l.id,
    b.title,
    m.name,
    m.type,
    l.borrowed
FROM loans l
INNER JOIN books b ON b.id = l.book_id
INNER JOIN members m ON m.id = l.member_id
WHERE l.returned IS NULL
ORDER BY l.borrowed, l.id;

-- Core 3: every member with the id of each loan they still have out,
-- including members with none (they get NULL), by member id, then loan id.

-- The returned test lives in ON: in WHERE it would drop those members.
SELECT
    m.id,
    m.name,
    l.id AS loan_id
FROM members m
LEFT JOIN loans l ON l.member_id = m.id AND l.returned IS NULL
ORDER BY m.id, l.id;

-- Core 4: books that have never been borrowed, by id.
SELECT b.id, b.title
FROM books b
LEFT JOIN loans l ON l.book_id = b.id
WHERE l.id IS NULL
ORDER BY b.id;

-- Core 5: everyone who has borrowed Pride and Prejudice, by borrowed date.
SELECT
    m.name,
    l.borrowed,
    l.returned
FROM loans l
INNER JOIN books b ON b.id = l.book_id
INNER JOIN members m ON m.id = l.member_id
WHERE b.title = 'Pride and Prejudice'
ORDER BY l.borrowed;

-- Core 6: members who share a name (a self join), each pair once.

-- m2.id > m1.id lists each pair once and stops a member pairing with themselves.
SELECT
    m1.name,
    m1.id AS first_id,
    m2.id AS second_id
FROM members m1
INNER JOIN members m2 ON m2.name = m1.name AND m2.id > m1.id
ORDER BY m1.name, m1.id;
