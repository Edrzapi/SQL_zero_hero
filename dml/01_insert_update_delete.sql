-- ============================================================
-- DML - INSERT, UPDATE, DELETE
-- ============================================================
-- Data Manipulation Language modifies the data inside tables.
-- These are the write operations of SQL.
-- ============================================================

-- Run sample_data/setup.sql first if you haven't already.
USE training_db;

-- ============================================================
-- INSERT - Adding Records
-- ============================================================

-- Insert a single row (all columns specified)
INSERT INTO trainers (first_name, last_name, email, speciality, hire_date)
VALUES ('Frank', 'Miller', 'frank.m@training.co', 'JavaScript, React', '2024-01-15');

-- Insert multiple rows in one statement
INSERT INTO delegates (first_name, last_name, email, company, signup_date) VALUES
('Amy',  'Scott',  'amy.s@acme.com',    'Acme Corp',   '2024-06-01'),
('Ryan', 'Cooper', 'ryan.c@globex.com', 'Globex Inc',  '2024-06-05');

-- Omitting optional columns uses their DEFAULT value:
-- INSERT INTO sessions (course_id, trainer_id, start_date)
-- VALUES (1, 1, '2024-11-01');
-- location defaults to 'Remote', max_capacity defaults to 12

-- ============================================================
-- UPDATE - Modifying Existing Records
-- ============================================================

-- Update a single row by primary key
UPDATE trainers
SET speciality = 'JavaScript, React, Node.js'
WHERE trainer_id = 6;

-- Update multiple rows matching a condition
UPDATE bookings
SET status = 'confirmed'
WHERE status = 'waitlisted';

-- Update with a calculated value
UPDATE courses
SET price = price * 1.10
WHERE level = 'advanced';

-- WARNING: UPDATE without WHERE modifies EVERY row in the table.
-- Always include a WHERE clause unless you intend to update all rows.

-- ============================================================
-- DELETE - Removing Records
-- ============================================================

-- Delete a specific row
DELETE FROM bookings
WHERE booking_id = 4;

-- Delete rows matching a condition (Ryan Cooper, added above,
-- is the only Globex delegate who signed up after June 2024)
DELETE FROM delegates
WHERE company = 'Globex Inc' AND signup_date > '2024-06-01';

-- A delegate who still has bookings cannot be deleted: the
-- foreign key in bookings blocks it.
-- DELETE FROM delegates WHERE delegate_id = 2;
-- Error 1451: Cannot delete or update a parent row: a foreign key
-- constraint fails
-- Delete (or move) their bookings first.

-- WARNING: DELETE without WHERE removes ALL rows.
-- Unlike TRUNCATE, DELETE can be rolled back inside a transaction.

-- ============================================================
-- Safe Practices
-- ============================================================

-- 1. Always use WHERE with UPDATE and DELETE
-- 2. Run a SELECT first to check which rows will be affected:
--    SELECT * FROM bookings WHERE status = 'cancelled';
--    Then: DELETE FROM bookings WHERE status = 'cancelled';
-- 3. Use transactions for multi-step operations (see transactions/)
