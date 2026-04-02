-- ============================================================
-- Aggregate Functions — COUNT, SUM, AVG, MIN, MAX, GROUP BY
-- ============================================================
-- Aggregate functions operate on sets of rows and return a
-- single result. Combined with GROUP BY, they answer business
-- questions about your data.
-- ============================================================

USE training_db;

-- ============================================================
-- Basic Aggregates (whole table)
-- ============================================================

-- How many courses exist?
SELECT COUNT(*) AS total_courses FROM courses;

-- What is the most expensive course?
SELECT MAX(price) AS highest_price FROM courses;

-- What is the cheapest?
SELECT MIN(price) AS lowest_price FROM courses;

-- Average course price
SELECT AVG(price) AS avg_price FROM courses;

-- Total revenue if every course ran once at full price
SELECT SUM(price) AS total_catalogue_value FROM courses;

-- ============================================================
-- GROUP BY — Aggregating by Category
-- ============================================================

-- Number of courses at each level
SELECT level, COUNT(*) AS course_count
FROM courses
GROUP BY level;

-- Average price per level
SELECT level, AVG(price) AS avg_price
FROM courses
GROUP BY level;

-- Number of delegates per company
SELECT company, COUNT(*) AS delegate_count
FROM delegates
GROUP BY company
ORDER BY delegate_count DESC;

-- Total bookings per session
SELECT session_id, COUNT(*) AS bookings
FROM bookings
WHERE status = 'confirmed'
GROUP BY session_id
ORDER BY bookings DESC;

-- ============================================================
-- HAVING — Filtering After Aggregation
-- ============================================================

-- WHERE filters rows BEFORE grouping.
-- HAVING filters groups AFTER aggregation.

-- Companies with more than 2 delegates
SELECT company, COUNT(*) AS delegate_count
FROM delegates
GROUP BY company
HAVING delegate_count > 2;

-- Levels where the average price exceeds 700
SELECT level, AVG(price) AS avg_price
FROM courses
GROUP BY level
HAVING avg_price > 700;

-- ============================================================
-- Combining Aggregates with Joins (preview)
-- ============================================================

-- Total confirmed bookings per course title
SELECT c.title, COUNT(b.booking_id) AS total_bookings
FROM courses c
JOIN sessions s ON c.course_id = s.course_id
JOIN bookings b ON s.session_id = b.session_id
WHERE b.status = 'confirmed'
GROUP BY c.title
ORDER BY total_bookings DESC;
