-- ============================================================
-- DQL: SELECT, WHERE, ORDER BY, LIMIT
-- ============================================================
-- Data Query Language retrieves data from the database.
-- SELECT is the most-used SQL statement. Technically DQL is a
-- subset of DML, so SELECT belongs to both categories.
-- ============================================================

USE training_db;

-- ============================================================
-- Basic SELECT
-- ============================================================

-- All columns, all rows.
SELECT * FROM courses;

-- Specific columns only.
SELECT first_name, last_name, email FROM trainers;

-- Column aliasing: rename columns in the output.
SELECT course_code AS code, title AS course_name, price FROM courses;

-- Calculated columns.
SELECT title, price, price * 1.2 AS price_with_vat FROM courses;

-- DISTINCT: return only unique values.
SELECT DISTINCT level FROM courses;
SELECT DISTINCT company FROM delegates;

-- ============================================================
-- Inspecting the Schema
-- ============================================================

-- See what databases exist on the server.
SHOW DATABASES;

-- See all tables in the current database.
SHOW TABLES;

-- See the column definitions for a table.
DESCRIBE trainers;

-- ============================================================
-- WHERE: Filtering Rows
-- ============================================================

-- Exact match.
SELECT * FROM courses WHERE level = 'beginner';

-- Not equal (both forms work in MySQL).
SELECT * FROM courses WHERE level != 'beginner';
-- SELECT * FROM courses WHERE level <> 'beginner';

-- ------------------------------------------------------------
-- Comparison operators
-- ------------------------------------------------------------

SELECT * FROM courses WHERE price > 700;
SELECT * FROM courses WHERE duration_days >= 3;
SELECT * FROM courses WHERE price < 600;

-- BETWEEN: inclusive range.
SELECT * FROM courses WHERE price BETWEEN 500 AND 750;

SELECT * FROM delegates
WHERE signup_date BETWEEN '2024-01-01' AND '2024-03-31';

-- IN: match against a list of values.
SELECT * FROM delegates WHERE company IN ('Acme Corp', 'Initech');

-- NOT IN: exclude from a list.
SELECT * FROM delegates WHERE company NOT IN ('Acme Corp');

-- ------------------------------------------------------------
-- LIKE: pattern matching
-- ------------------------------------------------------------
-- % matches any number of characters (including zero).
-- _ matches exactly one character.

SELECT * FROM delegates WHERE email LIKE '%@acme.com';
SELECT * FROM courses WHERE title LIKE 'Azure%';
SELECT * FROM trainers WHERE first_name LIKE '_a%';  -- second letter is 'a'

-- IS NULL / IS NOT NULL.
SELECT * FROM delegates WHERE company IS NULL;
SELECT * FROM delegates WHERE company IS NOT NULL;

-- ------------------------------------------------------------
-- Combining conditions: AND, OR
-- ------------------------------------------------------------

SELECT * FROM courses
WHERE level = 'beginner' AND price < 700;

SELECT * FROM courses
WHERE level = 'advanced' OR duration_days >= 5;

-- Use parentheses to control evaluation order.
SELECT * FROM courses
WHERE (level = 'beginner' OR level = 'intermediate')
  AND price < 800;

-- ============================================================
-- ORDER BY: Sorting Results
-- ============================================================

-- Ascending (default).
SELECT * FROM courses ORDER BY price;
SELECT * FROM courses ORDER BY price ASC;

-- Descending.
SELECT * FROM courses ORDER BY price DESC;

-- Multiple sort columns.
SELECT * FROM delegates ORDER BY company ASC, last_name ASC;

-- Ties: three courses cost 750, and rows that tie on every
-- ORDER BY column can come back in any order. Add a second
-- column that is unique (here course_code) when the order of
-- the tied rows matters, as the LIMIT queries below do.

-- ============================================================
-- LIMIT: Restricting Row Count
-- ============================================================

-- First 5 rows.
SELECT * FROM courses ORDER BY price DESC, course_code LIMIT 5;

-- Pagination: skip 5, take 5. MySQL also accepts the short form
-- LIMIT 5, 5 (offset first, then count).
SELECT * FROM delegates ORDER BY signup_date LIMIT 5 OFFSET 5;

-- LIMIT is useful for answering "top N" questions.

-- ============================================================
-- Putting It All Together
-- ============================================================

-- Top 3 most expensive beginner courses.
SELECT course_code, title, price
FROM courses
WHERE level = 'beginner'
ORDER BY price DESC, course_code
LIMIT 3;

-- Delegates from Acme Corp who signed up in Q1 2024, alphabetical.
SELECT first_name, last_name, signup_date
FROM delegates
WHERE company = 'Acme Corp'
  AND signup_date BETWEEN '2024-01-01' AND '2024-03-31'
ORDER BY last_name;

-- Courses with "SQL" in the title, cheapest first.
SELECT course_code, title, price
FROM courses
WHERE title LIKE '%SQL%'
ORDER BY price;
