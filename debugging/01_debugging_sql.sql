-- ============================================================
-- Debugging SQL Statements
-- ============================================================
-- Common errors, how to read error messages, and strategies
-- for finding and fixing problems in your queries.
-- ============================================================

USE training_db;

-- ============================================================
-- Reading Error Messages
-- ============================================================

-- MySQL error messages follow a pattern:
--   Error Code: NNNN. Description ... near 'text' at line N
--
-- The "near" portion tells you where the parser got confused.
-- Start debugging from that point and work backward.

-- ============================================================
-- Common Errors and Fixes
-- ============================================================

-- ------------------------------------------------------------
-- 1. Misspelling keywords
-- ------------------------------------------------------------

-- Wrong:
-- SELEVT * FROM courses;
-- Error: ... near 'SELEVT' at line 1
-- Fix: check spelling of SQL keywords.

SELECT * FROM courses;

-- ------------------------------------------------------------
-- 2. Missing semicolon
-- ------------------------------------------------------------

-- If a statement runs on into the next one, the parser sees
-- unexpected syntax. Add a semicolon at the end of each statement.

-- ------------------------------------------------------------
-- 3. No database selected
-- ------------------------------------------------------------

-- Error: No database selected
-- Fix: add USE database_name; at the top of your script,
-- or qualify table names: training_db.courses

-- USE training_db;
-- SELECT * FROM courses;

-- Or:
-- SELECT * FROM training_db.courses;

-- ------------------------------------------------------------
-- 4. Unknown column
-- ------------------------------------------------------------

-- Wrong:
-- SELECT fName FROM delegates;
-- Error: Unknown column 'fName' in 'field list'
-- Fix: check column names. Use DESCRIBE to see the table structure.

DESCRIBE delegates;
SELECT first_name FROM delegates;

-- ------------------------------------------------------------
-- 5. Duplicate primary key
-- ------------------------------------------------------------

-- Inserting a row with an ID that already exists.
-- Error: Duplicate entry '1' for key 'trainers.PRIMARY'
-- Fix: either use a different ID or omit the PK column
-- and let AUTO_INCREMENT handle it.

-- Wrong:
-- INSERT INTO trainers (trainer_id, first_name, last_name, email, hire_date)
-- VALUES (1, 'Test', 'User', 'test@training.co', '2024-01-01');

-- Fix: omit trainer_id.
-- INSERT INTO trainers (first_name, last_name, email, hire_date)
-- VALUES ('Test', 'User', 'test@training.co', '2024-01-01');

-- ------------------------------------------------------------
-- 6. Wrong data type
-- ------------------------------------------------------------

-- Inserting 'apples' into a numeric column.
-- Error: Incorrect decimal value: 'apples' for column 'price'
-- (an INT column says "Incorrect integer value")
-- Fix: use DESCRIBE to check the expected data type.

-- DESCRIBE courses;
-- The price column is DECIMAL. Provide a number, not text.

-- ------------------------------------------------------------
-- 7. Foreign key constraint failure
-- ------------------------------------------------------------

-- Inserting a booking that references a session_id that
-- does not exist.
-- Error: Cannot add or update a child row: a foreign key
--        constraint fails
-- Fix: make sure the referenced row exists first.

-- Wrong (session 999 does not exist):
-- INSERT INTO bookings (session_id, delegate_id, booking_date, status)
-- VALUES (999, 1, '2024-06-01', 'confirmed');

-- Fix: check which sessions exist.
SELECT session_id FROM sessions;

-- ------------------------------------------------------------
-- 8. Incorrect keyword order
-- ------------------------------------------------------------

-- The correct order for SELECT statements:
--   SELECT
--   FROM
--   JOIN ... ON
--   WHERE
--   GROUP BY
--   HAVING
--   ORDER BY
--   LIMIT

-- Wrong (WHERE after ORDER BY):
-- SELECT * FROM courses ORDER BY price WHERE level = 'beginner';

-- Fix:
SELECT * FROM courses WHERE level = 'beginner' ORDER BY price;

-- ------------------------------------------------------------
-- 9. Ambiguous column name
-- ------------------------------------------------------------

-- When joining tables that share a column name, qualify it
-- with the table alias.

-- Wrong:
-- SELECT course_id FROM sessions s JOIN courses c ON s.course_id = c.course_id;
-- Error: Column 'course_id' in field list is ambiguous

-- Fix: use the alias.
SELECT s.course_id FROM sessions s JOIN courses c ON s.course_id = c.course_id;

-- ------------------------------------------------------------
-- 10. JOIN with wrong keyword
-- ------------------------------------------------------------

-- Wrong (ON written as IN):
-- SELECT * FROM sessions s INNER JOIN courses c IN s.course_id = c.course_id;
-- Fix: use ON for join conditions.
SELECT * FROM sessions s INNER JOIN courses c ON s.course_id = c.course_id;

-- ============================================================
-- Debugging Strategies
-- ============================================================

-- 1. Format your SQL. Spread it across multiple lines so each
--    clause is easy to read.
--
-- 2. Read the error message carefully. The "near" text and
--    line number point to the problem area.
--
-- 3. Use DESCRIBE to check column names and data types.
--
-- 4. Build complex queries incrementally. Start with a simple
--    SELECT, then add JOINs, WHERE, GROUP BY one at a time.
--    Run after each addition to catch errors early.
--
-- 5. Use SELECT to test before UPDATE or DELETE. Write your
--    WHERE clause as a SELECT first to see which rows match,
--    then change it to UPDATE or DELETE.
--
-- 6. Check for missing commas between columns and missing
--    quotes around string values.
