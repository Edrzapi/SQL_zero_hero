-- ============================================================
-- Subqueries and Views
-- ============================================================
-- A subquery (nested query) places one SELECT inside another
-- to answer questions that require intermediate results.
-- The inner query runs first, and its result is fed to the
-- outer query. Views save queries as reusable virtual tables.
-- ============================================================

USE training_db;

-- ============================================================
-- Subquery in WHERE: Solving an Unknown Value
-- ============================================================

-- A common pattern: you need to filter by a value you do not
-- know in advance. The subquery calculates the unknown, then
-- the outer query uses it.

-- Courses priced above the average.
SELECT title, price
FROM courses
WHERE price > (SELECT AVG(price) FROM courses)
ORDER BY price DESC;

-- Breaking it down:
--   Inner query: SELECT AVG(price) FROM courses   -> returns a number
--   Outer query: uses that number in the WHERE clause

-- Delegates who have at least one confirmed booking.
SELECT first_name, last_name, email
FROM delegates
WHERE delegate_id IN (
    SELECT DISTINCT delegate_id
    FROM bookings
    WHERE status = 'confirmed'
);

-- The inner query returns a list of delegate_ids.
-- The outer query finds matching delegates.

-- ============================================================
-- Subquery in FROM: Derived Table
-- ============================================================

-- You can use a subquery as a temporary table in the FROM clause.
-- MySQL requires you to give the derived table an alias.

-- Average bookings per session.
SELECT AVG(booking_count) AS avg_bookings_per_session
FROM (
    SELECT session_id, COUNT(*) AS booking_count
    FROM bookings
    WHERE status = 'confirmed'
    GROUP BY session_id
) AS session_counts;

-- ============================================================
-- Correlated Subquery: References the Outer Query
-- ============================================================

-- A correlated subquery runs once per row of the outer query.
-- It references columns from the outer query.

-- For each course, show how many sessions have been scheduled.
SELECT
    c.title,
    (SELECT COUNT(*) FROM sessions s WHERE s.course_id = c.course_id) AS session_count
FROM courses c
ORDER BY session_count DESC, c.title;

-- The subquery refers to c.course_id from the outer query,
-- so it re-evaluates for each course row.

-- ============================================================
-- EXISTS: Check for Related Rows
-- ============================================================

-- EXISTS returns TRUE if the subquery returns at least one row.
-- It does not care about the values, only whether rows exist.

-- Trainers who have delivered at least one session.
SELECT first_name, last_name
FROM trainers t
WHERE EXISTS (
    SELECT 1 FROM sessions s WHERE s.trainer_id = t.trainer_id
);

-- Trainers who have NEVER been assigned a session.
SELECT first_name, last_name
FROM trainers t
WHERE NOT EXISTS (
    SELECT 1 FROM sessions s WHERE s.trainer_id = t.trainer_id
);
-- No rows on the fresh sample data: every trainer has a session.
-- After the DML module adds Frank Miller, he is listed here.

-- ============================================================
-- Views: Saved Queries
-- ============================================================

-- A view is a named SELECT statement stored in the database.
-- It behaves like a table but does not store data. It runs
-- the underlying query each time it is accessed.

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

-- Use the view like a table.
SELECT * FROM v_session_details WHERE location = 'London';

-- A view that summarises bookings per course.
CREATE OR REPLACE VIEW v_course_booking_counts AS
SELECT
    c.course_code,
    c.title,
    COUNT(b.booking_id) AS total_bookings
FROM courses c
LEFT JOIN sessions s ON c.course_id = s.course_id
LEFT JOIN bookings b ON s.session_id = b.session_id AND b.status = 'confirmed'
GROUP BY c.course_code, c.title;

SELECT * FROM v_course_booking_counts ORDER BY total_bookings DESC, course_code;

-- Views are useful for:
--   Simplifying complex joins so callers write simpler queries
--   Restricting access to certain columns (security)
--   Providing a stable interface while the underlying schema evolves

-- To remove a view:
-- DROP VIEW IF EXISTS v_session_details;
