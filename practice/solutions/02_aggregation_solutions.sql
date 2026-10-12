-- ============================================================
-- Solutions: Task 02 - Aggregation
-- ============================================================

USE training_db;

-- 1.
SELECT COUNT(*) AS total_courses FROM courses;

-- 2.
SELECT AVG(price) AS avg_price FROM courses;

-- 3.
SELECT SUM(price) AS total_advanced FROM courses WHERE level = 'advanced';

-- 4.
SELECT company, COUNT(*) AS delegate_count
FROM delegates GROUP BY company ORDER BY delegate_count DESC, company;

-- 5.
SELECT level, AVG(price) AS avg_price FROM courses GROUP BY level ORDER BY level;

-- 6.
SELECT company, COUNT(*) AS delegate_count
FROM delegates GROUP BY company HAVING delegate_count > 2
ORDER BY company;
-- No rows on the sample data: every company has exactly 2 delegates.

-- 7.
SELECT session_id, COUNT(*) AS confirmed
FROM bookings WHERE status = 'confirmed'
GROUP BY session_id
ORDER BY session_id;

-- 8.
SELECT MIN(price) AS cheapest, MAX(price) AS most_expensive FROM courses;

-- 9.
SELECT trainer_id, COUNT(*) AS session_count
FROM sessions GROUP BY trainer_id ORDER BY session_count DESC, trainer_id;

-- 10.
SELECT level, AVG(price) AS avg_price
FROM courses GROUP BY level HAVING avg_price > 650
ORDER BY level;
