-- ============================================================
-- Window Functions: RANK, ROW_NUMBER, LAG, LEAD, NTILE
-- ============================================================
-- Window functions perform calculations across a set of rows
-- related to the current row, without collapsing the result
-- set the way GROUP BY does. Every row keeps its identity.
--
-- Syntax:  function() OVER ([PARTITION BY ...] [ORDER BY ...])
--
-- PARTITION BY splits rows into groups (like GROUP BY, but
-- without collapsing). ORDER BY sets the row sequence within
-- each partition.
-- ============================================================

USE training_db;

-- ============================================================
-- ROW_NUMBER: Sequential Numbering
-- ============================================================

-- Assign a unique sequential number to each row.
-- No ties: even identical values get different numbers.

-- Number all courses by price (most expensive first).
-- Three courses cost 750: without the course_code tie-breaker
-- the database may number them in any order.
SELECT
    ROW_NUMBER() OVER (ORDER BY price DESC, course_code) AS row_num,
    course_code,
    title,
    price
FROM courses
ORDER BY row_num;

-- Row number across the whole table, ordered by level then code.
SELECT
    ROW_NUMBER() OVER (ORDER BY level, course_code) AS row_num,
    level,
    course_code,
    title
FROM courses
ORDER BY row_num;

-- ============================================================
-- RANK and DENSE_RANK: Handling Ties
-- ============================================================

-- RANK:       1, 2, 2, 4 (skips positions after a tie)
-- DENSE_RANK: 1, 2, 2, 3 (no gap after a tie)

SELECT
    title,
    level,
    price,
    RANK()       OVER (ORDER BY price DESC) AS price_rank,
    DENSE_RANK() OVER (ORDER BY price DESC) AS price_dense_rank
FROM courses
ORDER BY price_rank, title;

-- When to use which:
--   RANK       when the gap matters (competition rankings)
--   DENSE_RANK when you need consecutive numbering regardless of ties

-- ============================================================
-- PARTITION BY: Ranking Within Groups
-- ============================================================

-- PARTITION BY divides the result set into groups. The window
-- function resets for each partition, just like starting a
-- new sub-table.

-- Rank courses by price within each level.
SELECT
    level,
    title,
    price,
    RANK() OVER (PARTITION BY level ORDER BY price DESC) AS rank_in_level
FROM courses
ORDER BY level, rank_in_level, title;

-- Row number within each level.
SELECT
    ROW_NUMBER() OVER (PARTITION BY level ORDER BY course_code) AS num_in_level,
    level,
    course_code,
    title
FROM courses
ORDER BY level, num_in_level;

-- ============================================================
-- NTILE: Divide Rows into Buckets
-- ============================================================

-- NTILE(n) distributes rows into n roughly equal groups.
-- Useful for percentile bands, price tiers, or splitting
-- work across teams.

-- Split courses into 3 price tiers.
SELECT
    title,
    price,
    NTILE(3) OVER (ORDER BY price, course_code) AS price_tier
FROM courses
ORDER BY price, course_code;

-- Tier 1 = cheapest third, tier 3 = most expensive third.
-- NTILE cuts by row count, not by value, so the three 750
-- courses are split across tiers 2 and 3. The course_code
-- tie-breaker decides which one goes where.

-- ============================================================
-- LAG and LEAD: Access Adjacent Rows
-- ============================================================

-- LAG(column, offset, default) looks backward.
-- LEAD(column, offset, default) looks forward.
-- Default offset is 1 (previous/next row).

-- Compare each course's price to the previous one.
-- course_code breaks the ties, so "previous" is always the same row.
SELECT
    title,
    price,
    LAG(price) OVER (ORDER BY price, course_code) AS prev_price,
    price - LAG(price) OVER (ORDER BY price, course_code) AS price_gap
FROM courses
ORDER BY price, course_code;

-- Look ahead to the next course's price.
SELECT
    title,
    price,
    LEAD(price) OVER (ORDER BY price, course_code) AS next_price
FROM courses
ORDER BY price, course_code;

-- LAG with offset 2: look back 2 rows.
SELECT
    title,
    price,
    LAG(price, 2) OVER (ORDER BY price, course_code) AS two_back
FROM courses
ORDER BY price, course_code;

-- ============================================================
-- FIRST_VALUE and LAST_VALUE
-- ============================================================

-- FIRST_VALUE returns the value from the first row in the window.
-- LAST_VALUE returns the value from the last row, but beware:
-- with an ORDER BY the default frame is RANGE BETWEEN UNBOUNDED
-- PRECEDING AND CURRENT ROW (the rows so far plus any rows tied
-- with the current one), so LAST_VALUE usually just returns the
-- current row.

-- Show each course alongside the cheapest course in its level.
SELECT
    level,
    title,
    price,
    FIRST_VALUE(title) OVER (
        PARTITION BY level ORDER BY price, course_code
    ) AS cheapest_in_level
FROM courses
ORDER BY level, price, course_code;

-- To get the true last value, specify the full frame:
SELECT
    level,
    title,
    price,
    LAST_VALUE(title) OVER (
        PARTITION BY level ORDER BY price, course_code
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS most_expensive_in_level
FROM courses
ORDER BY level, price, course_code;

-- ============================================================
-- Running Totals and Moving Aggregates
-- ============================================================

-- A running total accumulates values row by row.

-- Cumulative booking count over time.
SELECT
    booking_date,
    COUNT(*) OVER (ORDER BY booking_date) AS running_total
FROM bookings
WHERE status = 'confirmed'
ORDER BY booking_date;

-- Two confirmed bookings share 2024-06-10, and both show 10:
-- the default RANGE frame counts every row tied with the current
-- one. Add ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
-- (and a tie-breaker such as booking_id) to count one row at a time.

-- Running sum of course prices ordered by price.
SELECT
    title,
    price,
    SUM(price) OVER (ORDER BY price) AS running_sum
FROM courses
ORDER BY price, course_code;
-- Tied prices share a running sum for the same reason.

-- ============================================================
-- Window Functions vs GROUP BY
-- ============================================================

-- GROUP BY collapses rows: one output row per group.
-- Window functions keep every row and add a calculated column.
--
-- Use GROUP BY when you want summary data (totals, averages).
-- Use window functions when you want detail plus context
-- (ranks, running totals, comparisons to adjacent rows).
--
-- Example: "average price per level" needs GROUP BY.
-- Example: "rank within each level" needs a window function.

-- ============================================================
-- Named Windows (MySQL 8.0+)
-- ============================================================

-- If you use the same OVER clause repeatedly, you can define
-- a named window to avoid repetition.

SELECT
    title,
    price,
    RANK()       OVER w AS price_rank,
    DENSE_RANK() OVER w AS price_dense,
    ROW_NUMBER() OVER w AS row_num
FROM courses
WINDOW w AS (ORDER BY price DESC)
ORDER BY row_num;
-- RANK and DENSE_RANK need the ties in w. ROW_NUMBER numbers the
-- tied 750 courses in no fixed order: give it its own OVER with a
-- tie-breaker (as at the top of this file) when that matters.
