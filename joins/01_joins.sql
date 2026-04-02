-- ============================================================
-- Joins — Combining Data from Multiple Tables
-- ============================================================
-- Joins retrieve related data across tables by matching
-- rows on a shared column (usually a foreign key).
-- ============================================================

USE training_db;

-- ============================================================
-- INNER JOIN — Only Matching Rows
-- ============================================================

-- Get each session with its course title and trainer name.
-- Only returns rows where both sides have a match.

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

-- ============================================================
-- LEFT JOIN — All Left Rows, Matched Right Where Available
-- ============================================================

-- All courses, including those with no scheduled sessions.
-- Courses without sessions show NULL for session columns.

SELECT
    c.course_code,
    c.title,
    s.session_id,
    s.start_date
FROM courses c
LEFT JOIN sessions s ON c.course_id = s.course_id
ORDER BY c.course_code;

-- Find courses that have NEVER been scheduled
SELECT c.course_code, c.title
FROM courses c
LEFT JOIN sessions s ON c.course_id = s.course_id
WHERE s.session_id IS NULL;

-- ============================================================
-- RIGHT JOIN — All Right Rows, Matched Left Where Available
-- ============================================================

-- All trainers, including those who haven't delivered any sessions.
-- Less common than LEFT JOIN — you can usually rewrite as a LEFT JOIN
-- by swapping the table order.

SELECT
    CONCAT(t.first_name, ' ', t.last_name) AS trainer,
    s.session_id,
    s.start_date
FROM sessions s
RIGHT JOIN trainers t ON s.trainer_id = t.trainer_id
ORDER BY t.last_name;

-- ============================================================
-- Multi-Table Joins — Chaining Relationships
-- ============================================================

-- Full booking details: who booked what course, with which trainer, when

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

-- ============================================================
-- Self Join — A Table Joined to Itself
-- ============================================================

-- Find delegates from the same company
-- (each pair appears once)

SELECT
    CONCAT(d1.first_name, ' ', d1.last_name) AS delegate_1,
    CONCAT(d2.first_name, ' ', d2.last_name) AS delegate_2,
    d1.company
FROM delegates d1
JOIN delegates d2
    ON d1.company = d2.company
    AND d1.delegate_id < d2.delegate_id
ORDER BY d1.company;

-- ============================================================
-- UNION — Combining Result Sets
-- ============================================================

-- Merge trainer and delegate email lists (removes duplicates)
SELECT first_name, last_name, email, 'trainer' AS role FROM trainers
UNION
SELECT first_name, last_name, email, 'delegate' AS role FROM delegates
ORDER BY last_name;

-- UNION ALL keeps duplicates (faster, no dedup step)
