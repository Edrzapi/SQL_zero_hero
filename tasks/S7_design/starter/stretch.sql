-- ============================================================
-- Task S7: Design - starter (Stretch)
-- ============================================================
-- Write your SQL under each exercise, in place of its
-- SELECT 'not implemented' line. The brief is in README.md.
-- SQLite: py -3.13 tasks/run_sql.py tasks/S7_design/starter/stretch.sql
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
SELECT 'not implemented' AS todo;

-- Stretch 2: every member's open loans against the limit for their
-- type, and how many more they may borrow, by id.
SELECT 'not implemented' AS todo;

-- Stretch 3: normalise the genre names into a lookup table genres
-- (id, name), filled from books with ids 1 to 9 A-Z, then count the
-- books per genre id.
SELECT 'not implemented' AS todo;

-- Stretch 4: Ben Taylor (102) cancels his reservation. Delete it, move
-- everyone behind him up one place, and show the queue.
SELECT 'not implemented' AS todo;
