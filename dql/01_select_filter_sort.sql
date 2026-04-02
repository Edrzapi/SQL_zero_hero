-- ============================================================
-- DQL — SELECT, WHERE, ORDER BY, LIMIT
-- ============================================================
-- Data Query Language retrieves data from the database.
-- SELECT is the most-used SQL statement.
-- ============================================================

USE training_db;

-- ============================================================
-- Basic SELECT
-- ============================================================

-- All columns, all rows
SELECT * FROM courses;

-- Specific columns only
SELECT first_name, last_name, email FROM trainers;

-- Column aliasing — rename columns in the output
SELECT course_code AS code, title AS course_name, price FROM courses;

-- Calculated columns
SELECT title, price, price * 1.2 AS price_with_vat FROM courses;

-- Distinct values — remove duplicates
SELECT DISTINCT level FROM courses;
SELECT DISTINCT company FROM delegates;

-- ============================================================
-- WHERE — Filtering Rows
-- ============================================================

-- Exact match
SELECT * FROM courses WHERE level = 'beginner';

-- Not equal
SELECT * FROM courses WHERE level != 'beginner';

-- Comparison operators
SELECT * FROM courses WHERE price > 700;
SELECT * FROM courses WHERE duration_days >= 3;

-- BETWEEN — inclusive range
SELECT * FROM courses WHERE price BETWEEN 500 AND 750;

-- IN — match against a list
SELECT * FROM delegates WHERE company IN ('Acme Corp', 'Initech');

-- NOT IN — exclude from a list
SELECT * FROM delegates WHERE company NOT IN ('Acme Corp');

-- LIKE — pattern matching
-- % matches any number of characters
-- _ matches exactly one character
SELECT * FROM delegates WHERE email LIKE '%@acme.com';
SELECT * FROM courses WHERE title LIKE 'Azure%';
SELECT * FROM trainers WHERE first_name LIKE '_a%';  -- second letter is 'a'

-- IS NULL / IS NOT NULL
SELECT * FROM delegates WHERE company IS NOT NULL;

-- Combining conditions with AND / OR
SELECT * FROM courses
WHERE level = 'beginner' AND price < 700;

SELECT * FROM courses
WHERE level = 'advanced' OR duration_days >= 5;

-- ============================================================
-- ORDER BY — Sorting Results
-- ============================================================

-- Ascending (default)
SELECT * FROM courses ORDER BY price;

-- Descending
SELECT * FROM courses ORDER BY price DESC;

-- Multiple sort columns
SELECT * FROM delegates ORDER BY company ASC, last_name ASC;

-- ============================================================
-- LIMIT — Restricting Row Count
-- ============================================================

-- First 5 rows
SELECT * FROM courses ORDER BY price DESC LIMIT 5;

-- Pagination: skip 5, take 5 (offset, count)
SELECT * FROM delegates ORDER BY signup_date LIMIT 5 OFFSET 5;

-- ============================================================
-- Combining Everything
-- ============================================================

-- Top 3 most expensive beginner courses
SELECT course_code, title, price
FROM courses
WHERE level = 'beginner'
ORDER BY price DESC
LIMIT 3;

-- Delegates from Acme Corp who signed up in 2024, alphabetical
SELECT first_name, last_name, signup_date
FROM delegates
WHERE company = 'Acme Corp' AND signup_date >= '2024-01-01'
ORDER BY last_name;
