-- ============================================================
-- Transactions — COMMIT, ROLLBACK, SAVEPOINT, ACID
-- ============================================================
-- A transaction groups SQL statements into an atomic unit.
-- Either ALL succeed (COMMIT) or ALL are undone (ROLLBACK).
-- ============================================================

USE training_db;

-- ============================================================
-- ACID Principles
-- ============================================================

-- Atomicity    — all or nothing. No partial updates.
-- Consistency  — the database moves from one valid state to another.
-- Isolation    — concurrent transactions don't interfere.
-- Durability   — committed data survives crashes.

-- Example: transferring money between accounts.
-- Debit account A and credit account B must both succeed.
-- If the credit fails, the debit must be reversed.

-- ============================================================
-- Auto-Commit (Default Behaviour)
-- ============================================================

-- By default, MySQL commits every statement immediately.
-- SET AUTOCOMMIT = 0 disables this so you control when to commit.

-- ============================================================
-- Manual Transaction Control
-- ============================================================

-- Start a transaction, make changes, then decide: commit or rollback.

START TRANSACTION;

-- Book a delegate onto a session
INSERT INTO bookings (session_id, delegate_id, booking_date, status)
VALUES (1, 12, CURDATE(), 'confirmed');

-- Check the booking looks correct
SELECT * FROM bookings WHERE delegate_id = 12 AND session_id = 1;

-- If everything looks good:
COMMIT;

-- If something went wrong:
-- ROLLBACK;

-- ============================================================
-- ROLLBACK — Undoing Changes
-- ============================================================

START TRANSACTION;

-- Accidentally delete all bookings
DELETE FROM bookings;

-- Check the damage
SELECT COUNT(*) AS remaining FROM bookings;
-- 0 rows — all gone

-- Undo everything since START TRANSACTION
ROLLBACK;

-- Verify the data is restored
SELECT COUNT(*) AS remaining FROM bookings;
-- All rows are back

-- ============================================================
-- SAVEPOINT — Partial Rollback
-- ============================================================

START TRANSACTION;

UPDATE courses SET price = price * 1.05 WHERE level = 'beginner';
SAVEPOINT after_beginner_update;

UPDATE courses SET price = price * 1.10 WHERE level = 'advanced';
-- Realise the advanced increase is too high

ROLLBACK TO after_beginner_update;
-- Advanced update is undone, beginner update is kept

COMMIT;
-- Only the beginner price increase is saved

-- ============================================================
-- Key Rules
-- ============================================================

-- 1. Always COMMIT or ROLLBACK — don't leave transactions open
-- 2. Keep transactions short — long transactions block other users
-- 3. Use SAVEPOINT for multi-step operations where partial rollback may be needed
-- 4. DDL statements (CREATE, ALTER, DROP) auto-commit in MySQL
--    — they cannot be rolled back
