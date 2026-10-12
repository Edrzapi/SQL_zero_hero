-- ============================================================
-- Task S7: Design - solution (Core)
-- ============================================================
-- SQLite: py -3.13 tasks/run_sql.py tasks/S7_design/solution/core.sql
-- MySQL 8: run tasks/setup_mysql.sql first, and run this file
-- with --force: Core 4 is meant to fail, four times.
--
-- The schema follows the same rules as data/schema.sql: ids come
-- from the data, every rule the database can check is a
-- constraint, and money is whole pence.
-- ============================================================

USE library;

-- Core 1: a loan_policies table holding the rules that S5 wrote as CASE
-- expressions: one row per member type with the loan length in days,
-- the fine per day late in pence, and the most loans allowed at once.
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

SELECT * FROM loan_policies ORDER BY type;

-- Core 2: a reservations table (task 10 Challenge 2, used by task 11):
-- a queue of members waiting for a book. A member can be in a book's
-- queue once, and each place in the queue belongs to one member.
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

-- Core 3: Ben Taylor (102) and then Chloe Evans (103) reserve Robinson
-- Crusoe (book 5) on 2026-10-12. Show the queue.
INSERT INTO reservations (id, book_id, member_id, position, created) VALUES
    (1, 5, 102, 1, '2026-10-12'),
    (2, 5, 103, 2, '2026-10-12');

SELECT
    r.position,
    m.name,
    b.title,
    r.created
FROM reservations r
INNER JOIN members m ON m.id = r.member_id
INNER JOIN books b ON b.id = r.book_id
ORDER BY r.book_id, r.position;

-- Core 4: show the constraints at work. Each insert must be rejected,
-- in this order:
--   102 reserves book 5 again              (UNIQUE book and member)
--   member 999 does not exist               (FOREIGN KEY)
--   position 0                              (CHECK)
--   Dev Patel (104) takes place 2 as well   (UNIQUE book and position)
-- Then count the reservations: still 2.
INSERT INTO reservations (id, book_id, member_id, position, created)
VALUES (3, 5, 102, 3, '2026-10-12');

INSERT INTO reservations (id, book_id, member_id, position, created)
VALUES (3, 5, 999, 3, '2026-10-12');

INSERT INTO reservations (id, book_id, member_id, position, created)
VALUES (3, 5, 104, 0, '2026-10-12');

INSERT INTO reservations (id, book_id, member_id, position, created)
VALUES (3, 5, 104, 2, '2026-10-12');

SELECT COUNT(*) AS reservations FROM reservations;

-- Core 5: the open loans with their due date, taking the loan length
-- from loan_policies instead of a CASE expression, by id.
-- ADDDATE is MySQL (run_sql.py adds it to SQLite).
SELECT
    l.id,
    m.name,
    m.type,
    l.borrowed,
    ADDDATE(l.borrowed, p.loan_days) AS due
FROM loans l
INNER JOIN members m ON m.id = l.member_id
INNER JOIN loan_policies p ON p.type = m.type
WHERE l.returned IS NULL
ORDER BY l.id;
