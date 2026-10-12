-- ============================================================
-- Aggregate Functions: COUNT, SUM, AVG, MIN, MAX, GROUP BY
-- ============================================================
-- Aggregate functions operate on sets of rows and return a
-- single summary value. Combined with GROUP BY, they answer
-- business questions about your data.
-- ============================================================

USE training_db;

-- ============================================================
-- Basic Aggregates (whole table)
-- ============================================================

-- An aggregate function takes multiple rows and returns one result.
-- When used without GROUP BY, the entire table is one group.

-- How many courses exist?
SELECT COUNT(*) AS total_courses FROM courses;

-- COUNT(*) counts all rows. COUNT(column) counts non-NULL values.
SELECT COUNT(company) AS delegates_with_company FROM delegates;

-- What is the most expensive course?
SELECT MAX(price) AS highest_price FROM courses;

-- What is the cheapest?
SELECT MIN(price) AS lowest_price FROM courses;

-- Average course price
SELECT AVG(price) AS avg_price FROM courses;

-- Total revenue if every course ran once at full price
SELECT SUM(price) AS total_catalogue_value FROM courses;

-- You can combine multiple aggregates in one query.
SELECT
    COUNT(*) AS total_courses,
    MIN(price) AS cheapest,
    MAX(price) AS most_expensive,
    AVG(price) AS average_price,
    SUM(price) AS catalogue_total
FROM courses;

-- ============================================================
-- GROUP BY: Aggregating by Category
-- ============================================================

-- GROUP BY splits rows into groups based on column values,
-- then applies the aggregate function to each group separately.

-- MySQL 8 does not sort the groups for you: add ORDER BY.
-- level is an ENUM, so it sorts in list order
-- (beginner, intermediate, advanced), not A-Z.

-- Number of courses at each level.
SELECT level, COUNT(*) AS course_count
FROM courses
GROUP BY level
ORDER BY level;

-- Average price per level.
SELECT level, AVG(price) AS avg_price
FROM courses
GROUP BY level
ORDER BY level;

-- Number of delegates per company.
SELECT company, COUNT(*) AS delegate_count
FROM delegates
GROUP BY company
ORDER BY delegate_count DESC, company;

-- Total bookings per session (confirmed only).
SELECT session_id, COUNT(*) AS bookings
FROM bookings
WHERE status = 'confirmed'
GROUP BY session_id
ORDER BY bookings DESC, session_id;

-- Multiple columns in GROUP BY: each unique combination
-- of values becomes its own group.
SELECT location, level, COUNT(*) AS session_count
FROM sessions s
JOIN courses c ON s.course_id = c.course_id
GROUP BY location, level
ORDER BY location, level;

-- ============================================================
-- HAVING: Filtering After Aggregation
-- ============================================================

-- WHERE filters individual rows BEFORE grouping.
-- HAVING filters groups AFTER aggregation.
-- You cannot use aggregate functions in WHERE.

-- Companies with more than 2 delegates.
SELECT company, COUNT(*) AS delegate_count
FROM delegates
GROUP BY company
HAVING delegate_count > 2
ORDER BY company;

-- Levels where the average price exceeds 700.
SELECT level, AVG(price) AS avg_price
FROM courses
GROUP BY level
HAVING avg_price > 700
ORDER BY level;

-- Sessions with 3 or more confirmed bookings.
SELECT session_id, COUNT(*) AS confirmed_bookings
FROM bookings
WHERE status = 'confirmed'
GROUP BY session_id
HAVING confirmed_bookings >= 3
ORDER BY session_id;

-- ============================================================
-- Correct Keyword Order
-- ============================================================

-- SELECT   (columns and aggregates)
-- FROM     (table)
-- WHERE    (filter rows before grouping)
-- GROUP BY (define the groups)
-- HAVING   (filter groups after aggregation)
-- ORDER BY (sort the final result)
-- LIMIT    (restrict row count)

-- ============================================================
-- Combining Aggregates with Joins
-- ============================================================

-- Total confirmed bookings per course title.
SELECT c.title, COUNT(b.booking_id) AS total_bookings
FROM courses c
JOIN sessions s ON c.course_id = s.course_id
JOIN bookings b ON s.session_id = b.session_id
WHERE b.status = 'confirmed'
GROUP BY c.title
ORDER BY total_bookings DESC, c.title;

-- Average session size per trainer.
SELECT
    CONCAT(t.first_name, ' ', t.last_name) AS trainer,
    COUNT(b.booking_id) AS total_delegates,
    COUNT(DISTINCT s.session_id) AS sessions_run,
    ROUND(COUNT(b.booking_id) / COUNT(DISTINCT s.session_id), 1) AS avg_per_session
FROM trainers t
JOIN sessions s ON t.trainer_id = s.trainer_id
JOIN bookings b ON s.session_id = b.session_id
WHERE b.status = 'confirmed'
GROUP BY t.trainer_id
ORDER BY avg_per_session DESC, trainer;
