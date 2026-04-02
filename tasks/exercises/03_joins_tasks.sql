-- ============================================================
-- Task 03: Joins — INNER, LEFT, Multi-Table
-- ============================================================

USE training_db;

-- 1. List all sessions with their course title.
--    (INNER JOIN sessions to courses)


-- 2. List all sessions with the trainer's full name.
--    (INNER JOIN sessions to trainers)


-- 3. List all courses, including any that have no sessions.
--    Show course_code, title, and session start_date.
--    (LEFT JOIN)


-- 4. Find courses that have never been scheduled.
--    (LEFT JOIN + WHERE ... IS NULL)


-- 5. Show the full booking details: delegate name, course
--    title, trainer name, start date, and booking status.
--    (Multi-table JOIN across bookings, sessions, courses,
--     trainers, delegates)


-- 6. List all delegates from the same company as pairs.
--    Each pair should appear only once.
--    (Self JOIN on delegates)


-- 7. How many confirmed bookings does each course have?
--    Show course title and count.
--    (JOIN + GROUP BY)


-- 8. Which trainer has delivered the most sessions?
--    Show their full name and session count.

