-- ============================================================
-- DCL — Users, Privileges, GRANT, REVOKE
-- ============================================================
-- Data Control Language manages who can access and modify
-- data. Essential for production database security.
-- ============================================================

-- ============================================================
-- Creating Users
-- ============================================================

-- Create a user that can connect from any host
-- CREATE USER 'trainer_app'@'%' IDENTIFIED BY 'strong_password_here';

-- Create a user restricted to localhost
-- CREATE USER 'local_admin'@'localhost' IDENTIFIED BY 'admin_pass_here';

-- ============================================================
-- GRANT — Assigning Privileges
-- ============================================================

-- Read-only access to the training_db
-- GRANT SELECT ON training_db.* TO 'trainer_app'@'%';

-- Full CRUD on specific tables
-- GRANT SELECT, INSERT, UPDATE, DELETE ON training_db.bookings TO 'trainer_app'@'%';

-- All privileges on the entire database
-- GRANT ALL PRIVILEGES ON training_db.* TO 'local_admin'@'localhost';

-- Apply the changes
-- FLUSH PRIVILEGES;

-- ============================================================
-- REVOKE — Removing Privileges
-- ============================================================

-- Remove INSERT and DELETE from the user
-- REVOKE INSERT, DELETE ON training_db.bookings FROM 'trainer_app'@'%';

-- Remove all privileges
-- REVOKE ALL PRIVILEGES ON training_db.* FROM 'trainer_app'@'%';

-- ============================================================
-- Checking Privileges
-- ============================================================

-- See what a user can do
-- SHOW GRANTS FOR 'trainer_app'@'%';

-- See current user
-- SELECT CURRENT_USER();

-- ============================================================
-- Principle of Least Privilege
-- ============================================================

-- Give each user only the access they need:
--   Application user  → SELECT, INSERT, UPDATE on specific tables
--   Reporting user    → SELECT only
--   Admin             → ALL PRIVILEGES (use sparingly)
--   CI/CD pipeline    → DDL + DML on deployment schemas only

-- Never give application accounts GRANT or DROP privileges.
-- Never use the root account for application connections.

-- ============================================================
-- Dropping Users
-- ============================================================

-- DROP USER IF EXISTS 'trainer_app'@'%';

-- Note: all statements above are commented out to prevent
-- accidental execution. Uncomment and run individually
-- on your own MySQL instance.
