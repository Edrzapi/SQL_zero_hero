-- ============================================================
-- Normalisation: 1NF, 2NF, 3NF
-- ============================================================
-- Normalisation reduces redundancy and ensures data integrity
-- by organising tables according to dependency rules.
-- Each normal form builds on the previous one.
-- ============================================================

-- ============================================================
-- The Problem: Unnormalised Data
-- ============================================================

-- Imagine storing training bookings in one flat table:
--
-- | booking_id | delegate | email          | course        | price | trainer  |
-- |------------|----------|----------------|---------------|-------|----------|
-- | 1          | James    | j@acme.com     | Python Fund.  | 750   | Alice    |
-- | 2          | James    | j@acme.com     | SQL Fund.     | 500   | Eve      |
-- | 3          | Sarah    | s@globex.com   | Python Fund.  | 750   | Alice    |
--
-- Problems:
--   James's email is duplicated. Update one row, miss another.
--   Course price stored per booking. Change price, update every row.
--   Delete James's bookings and you lose his contact details.

-- These are called update, insert, and delete anomalies.
-- Normalisation eliminates them.

-- ============================================================
-- 1NF: First Normal Form
-- ============================================================

-- Rules:
--   Each cell contains a single value (no lists or arrays)
--   Each row is unique (has a primary key)
--   Column names are unique and data types are consistent

-- Violation: a skills column with a comma-separated list.
--   | trainer_id | name  | skills             |
--   | 1          | Alice | Python, SQL, Azure  |
--
-- Fix: move skills to a separate table.
--   trainers:       trainer_id, name
--   trainer_skills:  trainer_id, skill

-- Another violation: repeating groups of columns.
--   | order_id | product_1 | product_2 | product_3 |
-- Fix: one row per product with a foreign key to the order.

-- ============================================================
-- 2NF: Second Normal Form
-- ============================================================

-- Rules:
--   Must be in 1NF
--   Every non-key column depends on the WHOLE primary key
--   (partial dependencies are removed)

-- This only matters for tables with composite keys.

-- Violation: course_title depends only on course_id, not
-- the full composite key (session_id, course_id).
--   | session_id | course_id | course_title | start_date |
--
-- course_title is a partial dependency: it depends on
-- course_id alone, not the whole key.
--
-- Fix: move course_title to the courses table.
--   sessions: session_id, course_id, start_date
--   courses:  course_id, course_title

-- ============================================================
-- 3NF: Third Normal Form
-- ============================================================

-- Rules:
--   Must be in 2NF
--   No transitive dependencies (non-key depends on non-key)
--   Every non-key column depends ONLY on the primary key

-- Violation: dept_name depends on dept_id, which depends
-- on employee_id. dept_name transitively depends on the PK.
--   | employee_id | name  | dept_id | dept_name   |
--
-- Fix: move dept_name to a departments table.
--   employees:   employee_id, name, dept_id
--   departments: dept_id, dept_name

-- Another example from a product catalogue:
--   | product_id | product_name | vendor_id | vendor_name |
-- vendor_name depends on vendor_id, not product_id.
-- Fix: separate vendors table.
--   products: product_id, product_name, vendor_id
--   vendors:  vendor_id, vendor_name

-- ============================================================
-- The training_db Schema is Already in 3NF
-- ============================================================

-- trainers, courses, delegates are independent entities.
-- sessions links courses to trainers via foreign keys.
-- bookings links sessions to delegates via foreign keys.
-- No redundant data. No transitive dependencies.

-- ============================================================
-- Beyond 3NF
-- ============================================================

-- Boyce-Codd Normal Form (BCNF) handles edge cases where
-- a non-candidate-key determines part of a candidate key.
-- In practice, 3NF is sufficient for most databases.

-- ============================================================
-- When NOT to Normalise
-- ============================================================

-- Reporting and analytics tables are often denormalised
-- deliberately. Joining 10 tables for every dashboard
-- query is slow.
--
-- Data warehouses use star schemas (fact + dimension tables)
-- where some redundancy is accepted for read performance.
--
-- Rule of thumb:
--   OLTP (transactional systems)  -> normalise to 3NF
--   OLAP (analytics, warehouses)  -> denormalise for speed
