-- ============================================================
-- Normalisation — 1NF, 2NF, 3NF
-- ============================================================
-- Normalisation reduces redundancy and ensures data integrity
-- by organising tables according to dependency rules.
-- ============================================================

-- ============================================================
-- The Problem — Unnormalised Data
-- ============================================================

-- Imagine storing everything in one flat table:
--
-- | order_id | customer | email         | product   | price | qty |
-- |----------|----------|---------------|-----------|-------|-----|
-- | 1        | Alice    | a@mail.com    | Laptop    | 999   | 1   |
-- | 2        | Alice    | a@mail.com    | Mouse     | 25    | 2   |
-- | 3        | Bob      | b@mail.com    | Laptop    | 999   | 1   |
--
-- Problems:
--   Alice's email is duplicated — update one, miss the other
--   Product price stored per order — change price, update every row
--   Delete Alice's orders — lose her contact details entirely

-- ============================================================
-- 1NF — First Normal Form
-- ============================================================

-- Rules:
--   Each cell contains a single value (no lists, no arrays)
--   Each row is unique (has a primary key)
--   Column names are unique and consistent

-- Violation: skills column contains a comma-separated list
--   | trainer_id | name  | skills             |
--   | 1          | Alice | Python, SQL, Azure  |
--
-- Fix: move skills to a separate table
--   trainers:       trainer_id, name
--   trainer_skills:  trainer_id, skill

-- ============================================================
-- 2NF — Second Normal Form
-- ============================================================

-- Rules:
--   Must be in 1NF
--   Every non-key column depends on the WHOLE primary key
--   (only relevant for composite keys)

-- Violation: course_title depends only on course_id, not session_id
--   | session_id | course_id | course_title | start_date |
--
-- Fix: move course_title to the courses table
--   sessions: session_id, course_id, start_date
--   courses:  course_id, course_title

-- ============================================================
-- 3NF — Third Normal Form
-- ============================================================

-- Rules:
--   Must be in 2NF
--   No transitive dependencies (non-key → non-key)
--   Every non-key column depends ONLY on the primary key

-- Violation: dept_name depends on dept_id, not on employee_id
--   | employee_id | name  | dept_id | dept_name   |
--
-- Fix: move dept_name to a departments table
--   employees:   employee_id, name, dept_id
--   departments: dept_id, dept_name

-- ============================================================
-- The training_db Schema is Already in 3NF
-- ============================================================

-- trainers, courses, delegates — independent entities
-- sessions — links courses to trainers (FKs only)
-- bookings — links sessions to delegates (FKs only)
-- No redundant data. No transitive dependencies.

-- ============================================================
-- When NOT to Normalise
-- ============================================================

-- Reporting/analytics tables are often denormalised deliberately.
-- Joining 10 tables for every dashboard query is slow.
-- Data warehouses use star schemas (fact + dimension tables)
-- where some redundancy is accepted for read performance.
--
-- Rule of thumb:
--   OLTP (transactional) — normalise to 3NF
--   OLAP (analytics)     — denormalise for speed
