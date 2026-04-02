-- ============================================================
-- Window Functions — RANK, ROW_NUMBER, LAG, LEAD
-- ============================================================
-- Window functions perform calculations across a set of rows
-- related to the current row — without collapsing the result
-- set like GROUP BY does.
-- ============================================================

USE training_db;

-- ============================================================
-- ROW_NUMBER — Sequential Numbering
-- ============================================================

-- Number all courses by price (most expensive first)
SELECT
    ROW_NUMBER() OVER (ORDER BY price DESC) AS row_num,
    course_code,
    title,
    price
FROM courses;

-- ============================================================
-- RANK and DENSE_RANK — Handling Ties
-- ============================================================

-- RANK:       1, 2, 2, 4 (skips after tie)
-- DENSE_RANK: 1, 2, 2, 3 (no skip after tie)

SELECT
    title,
    level,
    price,
    RANK() OVER (ORDER BY price DESC) AS price_rank,
    DENSE_RANK() OVER (ORDER BY price DESC) AS price_dense_rank
FROM courses;

-- ============================================================
-- PARTITION BY — Ranking Within Groups
-- ============================================================

-- Rank courses by price within each level
SELECT
    level,
    title,
    price,
    RANK() OVER (PARTITION BY level ORDER BY price DESC) AS rank_in_level
FROM courses;

-- ============================================================
-- NTILE — Divide Rows into Buckets
-- ============================================================

-- Split courses into 3 price tiers
SELECT
    title,
    price,
    NTILE(3) OVER (ORDER BY price) AS price_tier
FROM courses;

-- ============================================================
-- LAG and LEAD — Access Adjacent Rows
-- ============================================================

-- Compare each course's price to the previous one (ordered by price)
SELECT
    title,
    price,
    LAG(price) OVER (ORDER BY price) AS prev_price,
    price - LAG(price) OVER (ORDER BY price) AS price_diff
FROM courses;

-- Look ahead to the next course's price
SELECT
    title,
    price,
    LEAD(price) OVER (ORDER BY price) AS next_price
FROM courses;

-- ============================================================
-- FIRST_VALUE and LAST_VALUE
-- ============================================================

-- Show each course alongside the cheapest course in its level
SELECT
    level,
    title,
    price,
    FIRST_VALUE(title) OVER (PARTITION BY level ORDER BY price) AS cheapest_in_level
FROM courses;

-- ============================================================
-- Running Totals
-- ============================================================

-- Cumulative booking count over time
SELECT
    booking_date,
    COUNT(*) OVER (ORDER BY booking_date) AS running_total
FROM bookings
WHERE status = 'confirmed'
ORDER BY booking_date;

-- ============================================================
-- Window Functions vs GROUP BY
-- ============================================================

-- GROUP BY collapses rows: one output row per group.
-- Window functions keep all rows and add a calculated column.
--
-- Use GROUP BY when you want summary data.
-- Use window functions when you want detail + context.
