-- ============================================================
-- DDL — CREATE, ALTER, DROP
-- ============================================================
-- Data Definition Language defines the structure of your
-- database: creating tables, modifying columns, removing objects.
-- ============================================================

-- ============================================================
-- CREATE TABLE
-- ============================================================

-- Basic syntax:
-- CREATE TABLE table_name (
--     column_name DATA_TYPE CONSTRAINTS,
--     ...
-- );

-- Example with all common constraint types:
CREATE TABLE IF NOT EXISTS departments (
    dept_id      INT PRIMARY KEY AUTO_INCREMENT,
    dept_name    VARCHAR(50) NOT NULL UNIQUE,
    budget       DECIMAL(12,2) DEFAULT 0.00,
    created_at   DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- Foreign Keys — Linking Tables
-- ============================================================

-- Foreign keys enforce referential integrity:
-- you cannot insert a booking for a session that doesn't exist.

-- The sessions table references courses and trainers:
-- FOREIGN KEY (course_id) REFERENCES courses(course_id)

-- If you try to delete a course that has sessions, MySQL will
-- block the delete unless you use CASCADE or SET NULL:

-- ON DELETE CASCADE  — delete child rows when parent is deleted
-- ON DELETE SET NULL — set FK to NULL when parent is deleted
-- ON DELETE RESTRICT — block the delete (default behaviour)

-- ============================================================
-- ALTER TABLE — Modifying Existing Tables
-- ============================================================

-- Add a column
ALTER TABLE departments ADD COLUMN location VARCHAR(100);

-- Change a column's type
ALTER TABLE departments MODIFY COLUMN budget DECIMAL(14,2);

-- Rename a column
ALTER TABLE departments CHANGE COLUMN location office_location VARCHAR(100);

-- Drop a column
ALTER TABLE departments DROP COLUMN office_location;

-- Add a constraint after creation
-- ALTER TABLE departments ADD CONSTRAINT chk_budget CHECK (budget >= 0);

-- ============================================================
-- DROP — Removing Objects
-- ============================================================

-- Drop a table (and all its data — irreversible)
DROP TABLE IF EXISTS departments;

-- Drop an entire database
-- DROP DATABASE IF EXISTS test_db;

-- Use IF EXISTS to avoid errors when the object doesn't exist.
-- In production, never run DROP without confirming the target.

-- ============================================================
-- TRUNCATE vs DELETE
-- ============================================================

-- TRUNCATE TABLE trainers;
--   Removes ALL rows instantly. Cannot be rolled back.
--   Resets AUTO_INCREMENT. No WHERE clause possible.

-- DELETE FROM trainers;
--   Removes all rows but can be filtered with WHERE.
--   Can be rolled back inside a transaction.
--   Does NOT reset AUTO_INCREMENT.
