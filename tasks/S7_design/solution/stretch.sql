-- ============================================================
-- Task S7: Design - solution (Stretch)
-- ============================================================
-- SQLite: py -3.13 tasks/run_sql.py tasks/S7_design/solution/stretch.sql
-- ============================================================

USE library;

-- From Core 1 and 2: the loan_policies and reservations tables, with
-- the two reservations from Core 3.
DROP TABLE IF EXISTS genres;
DROP TABLE IF EXISTS reservations;
DROP TABLE IF EXISTS loan_policies;

CREATE TABLE loan_policies (
    type          VARCHAR(10) NOT NULL PRIMARY KEY CHECK (type IN ('standard', 'student', 'staff')),
    loan_days     INTEGER     NOT NULL CHECK (loan_days > 0),
    fine_per_day  INTEGER     NOT NULL CHECK (fine_per_day >= 0),
    max_loans     INTEGER     NOT NULL CHECK (max_loans > 0)
);

INSERT INTO loan_policies (type, loan_days, fine_per_day, max_loans) VALUES
    ('standard', 14, 25, 3),
    ('student', 21, 10, 5),
    ('staff', 28, 0, 10);

CREATE TABLE reservations (
    id         INTEGER NOT NULL PRIMARY KEY,
    book_id    INTEGER NOT NULL,
    member_id  INTEGER NOT NULL,
    position   INTEGER NOT NULL CHECK (position > 0),
    created    DATE    NOT NULL,
    FOREIGN KEY (book_id) REFERENCES books (id),
    FOREIGN KEY (member_id) REFERENCES members (id),
    UNIQUE (book_id, member_id),
    UNIQUE (book_id, position)
);

INSERT INTO reservations (id, book_id, member_id, position, created) VALUES
    (1, 5, 102, 1, '2026-10-12'),
    (2, 5, 103, 2, '2026-10-12');

-- Stretch 1: index loans by member (task 10 Stretch 2), then list Ella
-- Brown's (105) loans, by id. Explain in a comment which queries the
-- index helps.

-- Without the index the database reads every loan to find one
-- member's. With it, it goes straight to them. The open loans per
-- member count (S4 Core 6) and the limit check below use it too.
CREATE INDEX idx_loans_member ON loans (member_id);

SELECT id, book_id, borrowed, returned
FROM loans
WHERE member_id = 105
ORDER BY id;

-- Stretch 2: every member's open loans against the limit for their
-- type, and how many more they may borrow, by id.
SELECT
    m.id,
    m.name,
    m.type,
    COUNT(l.id)               AS open_loans,
    p.max_loans,
    p.max_loans - COUNT(l.id) AS can_borrow
FROM members m
INNER JOIN loan_policies p ON p.type = m.type
LEFT JOIN loans l ON l.member_id = m.id AND l.returned IS NULL
GROUP BY m.id, m.name, m.type, p.max_loans
ORDER BY m.id;

-- Stretch 3: normalise the genre names into a lookup table genres
-- (id, name), filled from books with ids 1 to 9 A-Z, then count the
-- books per genre id.

-- ROW_NUMBER gives the ids, so they are the same in every database.
-- The next step (not done here) would be a books.genre_id column with
-- a foreign key, replacing books.genre.
CREATE TABLE genres (
    id    INTEGER     NOT NULL PRIMARY KEY,
    name  VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO genres (id, name)
SELECT ROW_NUMBER() OVER (ORDER BY genre), genre
FROM (SELECT DISTINCT genre FROM books) g;

SELECT
    g.id,
    g.name,
    COUNT(b.id) AS books
FROM genres g
INNER JOIN books b ON b.genre = g.name
GROUP BY g.id, g.name
ORDER BY g.id;

-- Stretch 4: Ben Taylor (102) cancels his reservation. Delete it, move
-- everyone behind him up one place, and show the queue.
DELETE FROM reservations
WHERE book_id = 5 AND member_id = 102;

UPDATE reservations
SET position = position - 1
WHERE book_id = 5 AND position > 1;

SELECT
    r.position,
    m.name,
    r.created
FROM reservations r
INNER JOIN members m ON m.id = r.member_id
WHERE r.book_id = 5
ORDER BY r.position;
