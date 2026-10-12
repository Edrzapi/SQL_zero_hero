-- ============================================================
-- Solutions: Task 01 - Basics
-- ============================================================

USE training_db;

-- 1.
SELECT * FROM courses;

-- 2.
SELECT title, price FROM courses;

-- 3.
SELECT * FROM courses WHERE level = 'beginner';

-- 4.
SELECT * FROM courses WHERE price > 700;

-- 5.
SELECT * FROM delegates WHERE company = 'Acme Corp';

-- 6.
SELECT * FROM courses WHERE duration_days >= 3 ORDER BY price DESC, course_code;

-- 7. Three courses tie at 750 for third place: the course_code
--    tie-breaker makes LIMIT pick the same one every time.
SELECT * FROM courses ORDER BY price DESC, course_code LIMIT 3;

-- 8.
SELECT * FROM trainers WHERE speciality LIKE '%Python%';

-- 9.
SELECT * FROM delegates
WHERE signup_date BETWEEN '2024-01-01' AND '2024-03-31';

-- 10.
SELECT DISTINCT company FROM delegates ORDER BY company;
