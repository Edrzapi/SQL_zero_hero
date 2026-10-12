-- ============================================================
-- Solutions: Task 03 - Joins
-- ============================================================

USE training_db;

-- 1.
SELECT s.session_id, c.title, s.start_date
FROM sessions s INNER JOIN courses c ON s.course_id = c.course_id
ORDER BY s.session_id;

-- 2.
SELECT s.session_id, CONCAT(t.first_name, ' ', t.last_name) AS trainer, s.start_date
FROM sessions s INNER JOIN trainers t ON s.trainer_id = t.trainer_id
ORDER BY s.session_id;

-- 3.
SELECT c.course_code, c.title, s.start_date
FROM courses c LEFT JOIN sessions s ON c.course_id = s.course_id
ORDER BY c.course_code, s.start_date;

-- 4.
SELECT c.course_code, c.title
FROM courses c LEFT JOIN sessions s ON c.course_id = s.course_id
WHERE s.session_id IS NULL;

-- 5.
SELECT
    CONCAT(d.first_name, ' ', d.last_name) AS delegate,
    c.title AS course,
    CONCAT(t.first_name, ' ', t.last_name) AS trainer,
    s.start_date,
    b.status
FROM bookings b
JOIN sessions s ON b.session_id = s.session_id
JOIN courses c ON s.course_id = c.course_id
JOIN trainers t ON s.trainer_id = t.trainer_id
JOIN delegates d ON b.delegate_id = d.delegate_id
ORDER BY s.start_date, delegate;

-- 6.
SELECT
    CONCAT(d1.first_name, ' ', d1.last_name) AS delegate_1,
    CONCAT(d2.first_name, ' ', d2.last_name) AS delegate_2,
    d1.company
FROM delegates d1
JOIN delegates d2 ON d1.company = d2.company AND d1.delegate_id < d2.delegate_id
ORDER BY d1.company;

-- 7.
SELECT c.title, COUNT(b.booking_id) AS total_bookings
FROM courses c
JOIN sessions s ON c.course_id = s.course_id
JOIN bookings b ON s.session_id = b.session_id
WHERE b.status = 'confirmed'
GROUP BY c.title
ORDER BY total_bookings DESC, c.title;

-- 8.
SELECT CONCAT(t.first_name, ' ', t.last_name) AS trainer, COUNT(*) AS sessions
FROM trainers t JOIN sessions s ON t.trainer_id = s.trainer_id
GROUP BY t.trainer_id ORDER BY sessions DESC LIMIT 1;
