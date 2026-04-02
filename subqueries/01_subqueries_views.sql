-- ============================================================
-- Subqueries and Views
-- ============================================================
-- Subqueries nest one SELECT inside another to answer
-- questions that require intermediate results.
-- Views save queries as reusable virtual tables.
-- ============================================================

USE training_db;

-- ============================================================
-- Subquery in WHERE — Filter Against a Calculated Value
-- ============================================================

-- Courses priced above the average
SELECT title, price
FROM courses
WHERE price > (SELECT AVG(price) FROM courses)
ORDER BY price DESC;

-- Delegates who have at least one confirmed booking
SELECT first_name, last_name, email
FROM delegates
WHERE delegate_id IN (
    SELECT DISTINCT delegate_id
    FROM bookings
    WHERE status = 'confirmed'
);

-- ============================================================
-- Subquery in FROM — Derived Table
-- ============================================================

-- Average bookings per session
SELECT AVG(booking_count) AS avg_bookings_per_session
FROM (
    SELECT session_id, COUNT(*) AS booking_count
    FROM bookings
    WHERE status = 'confirmed'
    GROUP BY session_id
) AS session_counts;

-- ============================================================
-- Correlated Subquery — References the Outer Query
-- ============================================================

-- For each course, show how many sessions have been scheduled
SELECT
    c.title,
    (SELECT COUNT(*) FROM sessions s WHERE s.course_id = c.course_id) AS session_count
FROM courses c
ORDER BY session_count DESC;

-- ============================================================
-- EXISTS — Check for Related Rows
-- ============================================================

-- Trainers who have delivered at least one session
SELECT first_name, last_name
FROM trainers t
WHERE EXISTS (
    SELECT 1 FROM sessions s WHERE s.trainer_id = t.trainer_id
);

-- ============================================================
-- Views — Saved Queries
-- ============================================================

-- A view is a named SELECT statement stored in the database.
-- It behaves like a table but doesn't store data — it runs the
-- query each time it's accessed.

CREATE OR REPLACE VIEW v_session_details AS
SELECT
    s.session_id,
    c.course_code,
    c.title AS course,
    CONCAT(t.first_name, ' ', t.last_name) AS trainer,
    s.start_date,
    s.location,
    s.max_capacity
FROM sessions s
JOIN courses c ON s.course_id = c.course_id
JOIN trainers t ON s.trainer_id = t.trainer_id;

-- Use the view like a table
SELECT * FROM v_session_details WHERE location = 'London';

-- Views are useful for:
--   Simplifying complex joins
--   Restricting access to certain columns
--   Providing a stable interface while the schema evolves
