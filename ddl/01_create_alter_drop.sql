-- ============================================================
-- DDL: CREATE, ALTER, DROP
-- ============================================================
-- Data Definition Language defines the structure of your
-- database: creating tables, modifying columns, removing
-- objects. DDL operates on the schema, not the data.
-- ============================================================

-- The examples below work in training_db (run
-- sample_data/setup.sql first if you haven't already).
USE training_db;

-- ============================================================
-- CREATE DATABASE
-- ============================================================

-- CREATE DATABASE some_database;
-- CREATE DATABASE IF NOT EXISTS some_database;

-- IF NOT EXISTS prevents errors when the database already exists.
-- USE some_database;  -- switch to it

-- ============================================================
-- CREATE TABLE
-- ============================================================

-- Basic syntax:
-- CREATE TABLE table_name (
--     column_name DATA_TYPE CONSTRAINTS,
--     ...
--     PRIMARY KEY (column_name),
--     FOREIGN KEY (column_name) REFERENCES other_table(pk_column)
-- );

-- Example with common constraint types.
CREATE TABLE IF NOT EXISTS departments (
    dept_id      INT PRIMARY KEY AUTO_INCREMENT,
    dept_name    VARCHAR(50) NOT NULL UNIQUE,
    budget       DECIMAL(12,2) DEFAULT 0.00,
    created_at   DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- Primary Keys
-- ============================================================

-- A PRIMARY KEY uniquely identifies each row.
-- It is a combination of NOT NULL and UNIQUE.
-- A table can only have one primary key.

-- A primary key can span multiple columns (composite key).
-- Use a composite key when no single column is unique on its own.

-- Example: an enrolment table where the same delegate can
-- attend the same course on different dates, but not twice
-- on the same date.
--
-- CREATE TABLE enrolments (
--     delegate_id INT NOT NULL,
--     course_id   INT NOT NULL,
--     enrol_date  DATE NOT NULL,
--     PRIMARY KEY (delegate_id, course_id, enrol_date),
--     FOREIGN KEY (delegate_id) REFERENCES delegates(delegate_id),
--     FOREIGN KEY (course_id)   REFERENCES courses(course_id)
-- );

-- ============================================================
-- Foreign Keys: Linking Tables
-- ============================================================

-- Foreign keys enforce referential integrity: you cannot
-- insert a booking for a session that does not exist.

-- The sessions table references courses and trainers:
-- FOREIGN KEY (course_id)  REFERENCES courses(course_id)
-- FOREIGN KEY (trainer_id) REFERENCES trainers(trainer_id)

-- Naming convention: prefix FK columns with fk_ to make
-- the relationship obvious when reading the schema.

-- ON DELETE behaviour:
--   CASCADE   -- delete child rows when parent is deleted
--   SET NULL  -- set FK to NULL when parent is deleted
--   RESTRICT  -- block the delete (default)

-- ============================================================
-- ALTER TABLE: Modifying Existing Tables
-- ============================================================

-- Add a column.
ALTER TABLE departments ADD COLUMN location VARCHAR(100);

-- Change a column's data type.
ALTER TABLE departments MODIFY COLUMN budget DECIMAL(14,2);

-- Rename a column.
ALTER TABLE departments CHANGE COLUMN location office_location VARCHAR(100);

-- Drop a column.
ALTER TABLE departments DROP COLUMN office_location;

-- Add a constraint after creation.
-- ALTER TABLE departments ADD CONSTRAINT chk_budget CHECK (budget >= 0);

-- ALTER becomes harder once data exists, so get the design
-- right before loading records where possible.

-- ============================================================
-- DROP: Removing Objects
-- ============================================================

-- Drop a table (and all its data, irreversible).
DROP TABLE IF EXISTS departments;

-- Drop an entire database.
-- DROP DATABASE IF EXISTS test_db;

-- Use IF EXISTS to avoid errors when the object is already gone.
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

-- Both are refused on training_db's trainers table, because
-- sessions has a foreign key to it:
--   TRUNCATE: Error 1701, Cannot truncate a table referenced in
--             a foreign key constraint
--   DELETE:   Error 1451, Cannot delete or update a parent row
-- Child tables (bookings) must be emptied first.
