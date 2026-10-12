-- ============================================================
-- Joins: Combining Data from Multiple Tables
-- ============================================================
-- Joins retrieve related data across tables by matching
-- rows on a shared column, usually a foreign key to a
-- primary key. This is the core mechanism behind relational
-- databases: store data once, link it with keys.
-- ============================================================

USE training_db;

-- ============================================================
-- INNER JOIN: Only Matching Rows
-- ============================================================

-- An INNER JOIN returns rows where both tables have a match.
-- Rows with no match on either side are excluded.

-- Get each session with its course title and trainer name.
SELECT
    s.session_id,
    c.title AS course,
    CONCAT(t.first_name, ' ', t.last_name) AS trainer,
    s.start_date,
    s.location
FROM sessions s
INNER JOIN courses c ON s.course_id = c.course_id
INNER JOIN trainers t ON s.trainer_id = t.trainer_id
ORDER BY s.start_date;

-- Note: JOIN and INNER JOIN are identical. The keyword INNER
-- is optional but makes the intent clearer when reading.

-- ------------------------------------------------------------
-- How it works
-- ------------------------------------------------------------
-- sessions has course_id (FK) pointing to courses.course_id (PK)
-- sessions has trainer_id (FK) pointing to trainers.trainer_id (PK)
-- The ON clause specifies which columns to match.

-- Aliasing tables (s, c, t) keeps queries readable.
-- Always qualify column names with the alias when joining
-- to avoid ambiguous column errors.

-- ============================================================
-- LEFT OUTER JOIN: All Left Rows, Matched Right Where Available
-- ============================================================

-- A LEFT JOIN returns every row from the left table.
-- Where there is no match in the right table, columns from
-- the right table are filled with NULL.

-- All courses, including those with no scheduled sessions.
SELECT
    c.course_code,
    c.title,
    s.session_id,
    s.start_date
FROM courses c
LEFT JOIN sessions s ON c.course_id = s.course_id
ORDER BY c.course_code, s.start_date;

-- Courses with no sessions will show NULL for session columns.
-- Every course in the sample data has a session, so add a course
-- of your own to see one (and to see a row in the next query).

-- ------------------------------------------------------------
-- Using LEFT JOIN to find "orphan" rows
-- ------------------------------------------------------------

-- Find courses that have NEVER been scheduled.
-- The IS NULL check on the right table's PK identifies
-- rows with no match.
SELECT c.course_code, c.title
FROM courses c
LEFT JOIN sessions s ON c.course_id = s.course_id
WHERE s.session_id IS NULL;

-- This pattern is common: LEFT JOIN + WHERE right.pk IS NULL
-- gives you "everything on the left with nothing on the right."

-- ============================================================
-- RIGHT OUTER JOIN: All Right Rows, Matched Left Where Available
-- ============================================================

-- A RIGHT JOIN is the mirror of LEFT JOIN: every row from
-- the right table is returned, with NULLs where the left
-- table has no match.

-- All trainers, including those who haven't delivered sessions.
SELECT
    CONCAT(t.first_name, ' ', t.last_name) AS trainer,
    s.session_id,
    s.start_date
FROM sessions s
RIGHT JOIN trainers t ON s.trainer_id = t.trainer_id
ORDER BY t.last_name, s.start_date;

-- Every trainer in the fresh sample data has a session. After the
-- DML module adds Frank Miller, he appears with NULL session columns.

-- In practice, you can always rewrite a RIGHT JOIN as a LEFT
-- JOIN by swapping the table order. Most teams standardise
-- on LEFT JOIN for consistency.

-- ============================================================
-- Multi-Table Joins: Chaining Relationships
-- ============================================================

-- Real queries often join three, four, or more tables.
-- Each JOIN adds one more relationship to the chain.

-- Full booking details: who booked what course, which trainer, when.
SELECT
    CONCAT(d.first_name, ' ', d.last_name) AS delegate,
    d.company,
    c.title AS course,
    CONCAT(t.first_name, ' ', t.last_name) AS trainer,
    s.start_date,
    s.location,
    b.status
FROM bookings b
JOIN sessions s ON b.session_id = s.session_id
JOIN courses c ON s.course_id = c.course_id
JOIN trainers t ON s.trainer_id = t.trainer_id
JOIN delegates d ON b.delegate_id = d.delegate_id
ORDER BY s.start_date, d.last_name;

-- This mirrors a real reporting query: starting from bookings
-- and following the foreign keys outward to get full context.

-- ============================================================
-- Self Join: A Table Joined to Itself
-- ============================================================

-- A self join treats one table as two separate copies.
-- Useful for comparing rows within the same table.

-- Find delegates from the same company (each pair once).
SELECT
    CONCAT(d1.first_name, ' ', d1.last_name) AS delegate_1,
    CONCAT(d2.first_name, ' ', d2.last_name) AS delegate_2,
    d1.company
FROM delegates d1
JOIN delegates d2
    ON d1.company = d2.company
    AND d1.delegate_id < d2.delegate_id
ORDER BY d1.company;

-- The d1.delegate_id < d2.delegate_id condition prevents
-- listing the same pair twice (Alice-Bob and Bob-Alice)
-- and prevents pairing a delegate with themselves.

-- ============================================================
-- Set Operators: UNION and UNION ALL
-- ============================================================

-- UNION combines result sets from two SELECT statements.
-- Both queries must return the same number of columns
-- with compatible data types.

-- Merge trainer and delegate email lists (removes duplicates).
SELECT first_name, last_name, email, 'trainer' AS role FROM trainers
UNION
SELECT first_name, last_name, email, 'delegate' AS role FROM delegates
ORDER BY last_name;

-- UNION ALL keeps duplicates and runs faster (no dedup step).
-- Use UNION ALL when you know there are no duplicates or
-- when duplicates are acceptable.

-- ============================================================
-- Common Join Mistakes
-- ============================================================

-- 1. Forgetting the ON clause: produces a CROSS JOIN (every
--    row paired with every other row). Rarely what you want.
--
-- 2. Joining on the wrong column: results look plausible but
--    the data relationships are wrong. Always check your FKs.
--
-- 3. Missing table alias qualifiers: leads to "ambiguous column"
--    errors when both tables have a column with the same name.
--
-- 4. Using INNER JOIN when you need LEFT JOIN: silently drops
--    rows that have no match, making it look like data is missing.
