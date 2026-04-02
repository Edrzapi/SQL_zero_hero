-- ============================================================
-- Task 04: Subqueries and Window Functions
-- ============================================================

USE training_db;

-- SUBQUERIES

-- 1. Find all courses priced above the average.


-- 2. Find delegates who have at least one confirmed booking.
--    (Use IN with a subquery)


-- 3. For each course, show how many sessions have been
--    scheduled using a correlated subquery.


-- 4. Find trainers who have never been assigned a session.
--    (Use NOT EXISTS)


-- WINDOW FUNCTIONS

-- 5. Rank all courses by price (most expensive first).
--    Show title, price, and rank.


-- 6. Within each level, rank courses by price.
--    (Use PARTITION BY)


-- 7. For each course ordered by price, show the price
--    difference from the previous course.
--    (Use LAG)


-- 8. Show a running total of confirmed bookings
--    ordered by booking_date.


-- 9. Split all courses into 3 price tiers using NTILE.


-- 10. Create a view called v_booking_summary that shows
--     delegate name, course title, session date, and status.

