-- ============================================================
-- Solutions: Task 04 - Subqueries and Window Functions
-- ============================================================

USE training_db;

-- 1.
SELECT title, price FROM courses
WHERE price > (SELECT AVG(price) FROM courses)
ORDER BY price DESC;

-- 2.
SELECT first_name, last_name FROM delegates
WHERE delegate_id IN (
    SELECT DISTINCT delegate_id FROM bookings WHERE status = 'confirmed'
);

-- 3.
SELECT c.title,
    (SELECT COUNT(*) FROM sessions s WHERE s.course_id = c.course_id) AS session_count
FROM courses c ORDER BY session_count DESC, c.title;

-- 4.
SELECT first_name, last_name FROM trainers t
WHERE NOT EXISTS (SELECT 1 FROM sessions s WHERE s.trainer_id = t.trainer_id);

-- 5.
SELECT title, price, RANK() OVER (ORDER BY price DESC) AS price_rank
FROM courses
ORDER BY price_rank, title;

-- 6.
SELECT level, title, price,
    RANK() OVER (PARTITION BY level ORDER BY price DESC) AS rank_in_level
FROM courses
ORDER BY level, rank_in_level, title;

-- 7.
SELECT title, price,
    price - LAG(price) OVER (ORDER BY price, course_code) AS diff_from_previous
FROM courses
ORDER BY price, course_code;

-- 8.
SELECT booking_date,
    COUNT(*) OVER (ORDER BY booking_date) AS running_total
FROM bookings WHERE status = 'confirmed'
ORDER BY booking_date;

-- 9.
SELECT title, price, NTILE(3) OVER (ORDER BY price, course_code) AS price_tier
FROM courses
ORDER BY price, course_code;

-- 10.
CREATE OR REPLACE VIEW v_booking_summary AS
SELECT
    CONCAT(d.first_name, ' ', d.last_name) AS delegate,
    c.title AS course,
    s.start_date,
    b.status
FROM bookings b
JOIN sessions s ON b.session_id = s.session_id
JOIN courses c ON s.course_id = c.course_id
JOIN delegates d ON b.delegate_id = d.delegate_id;
