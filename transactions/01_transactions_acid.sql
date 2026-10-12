-- ============================================================
-- Transactions: COMMIT, ROLLBACK, SAVEPOINT, ACID
-- ============================================================
-- A transaction groups SQL statements into an atomic unit.
-- Either ALL succeed (COMMIT) or ALL are undone (ROLLBACK).
-- ============================================================

USE training_db;

-- ============================================================
-- ACID Principles
-- ============================================================

-- Atomicity    -- all or nothing. No partial updates.
-- Consistency  -- the database moves from one valid state to another.
-- Isolation    -- concurrent transactions do not interfere.
-- Durability   -- committed data survives crashes.

-- ------------------------------------------------------------
-- ACID in action: a bank transfer
-- ------------------------------------------------------------
-- Debit account A and credit account B must both succeed.
-- If the credit fails, the debit must be reversed.
--
-- Atomic:     money cannot leave A without arriving in B.
-- Consistent: the transfer cannot complete if writing a
--             statement entry fails (violating a constraint).
-- Isolated:   another transaction cannot alter the balance
--             mid-transfer.
-- Durable:    once committed, the transfer survives a power cut.

-- ============================================================
-- Auto-Commit (Default Behaviour)
-- ============================================================

-- By default, MySQL commits every statement immediately.
-- Each INSERT, UPDATE, DELETE is its own one-statement transaction.
-- SET AUTOCOMMIT = 0 disables this so you control when to commit.

-- ============================================================
-- COMMIT: Making Changes Permanent
-- ============================================================

-- Once you COMMIT, the changes are saved permanently.
-- They cannot be undone.

START TRANSACTION;

INSERT INTO bookings (session_id, delegate_id, booking_date, status)
VALUES (1, 12, CURDATE(), 'confirmed');

-- Check the booking looks correct.
SELECT * FROM bookings WHERE delegate_id = 12 AND session_id = 1;

-- Save permanently.
COMMIT;

-- ============================================================
-- ROLLBACK: Undoing Changes
-- ============================================================

-- ROLLBACK undoes everything since START TRANSACTION.
-- You can only rollback BEFORE committing.

START TRANSACTION;

-- Accidentally delete all bookings.
DELETE FROM bookings;

-- Check the damage.
SELECT COUNT(*) AS remaining FROM bookings;
-- remaining is 0

-- Undo everything.
ROLLBACK;

-- Verify the data is restored.
SELECT COUNT(*) AS remaining FROM bookings;
-- All rows are back.

-- ============================================================
-- SAVEPOINT: Partial Rollback
-- ============================================================

-- SAVEPOINTs let you set markers within a transaction.
-- You can roll back to a specific marker without undoing
-- everything.

START TRANSACTION;

UPDATE courses SET price = price * 1.05 WHERE level = 'beginner';
SAVEPOINT after_beginner_update;

UPDATE courses SET price = price * 1.10 WHERE level = 'advanced';
-- The advanced increase is too high.

ROLLBACK TO after_beginner_update;
-- Advanced update is undone. Beginner update is kept.

COMMIT;
-- Only the beginner price increase is saved.

-- ============================================================
-- Key Rules
-- ============================================================

-- 1. Always COMMIT or ROLLBACK. Do not leave transactions open.
--    Open transactions hold locks and block other users.
-- 2. Keep transactions short. Long transactions increase the
--    risk of deadlocks and lock contention.
-- 3. Use SAVEPOINT for multi-step operations where partial
--    rollback may be needed.
-- 4. DDL statements (CREATE, ALTER, DROP) cause an implicit
--    COMMIT in MySQL. They cannot be rolled back.
