-- ============================================================
-- DCL: Users, Privileges, GRANT, REVOKE
-- ============================================================
-- Data Control Language manages who can access and modify
-- data. Essential for production database security.
-- ============================================================

-- ============================================================
-- User Accounts
-- ============================================================

-- A MySQL user account has two parts: username and hostname.
-- Format: 'username'@'hostname'
--
-- The hostname controls WHERE the user can connect from.
-- Examples:
--   'app_user'@'localhost'       -- only from the local machine
--   'app_user'@'192.168.1.%'    -- from any IP in that subnet
--   'app_user'@'%'              -- from any host
--
-- Two accounts can share a username if their hostnames differ.
-- 'jeff'@'localhost' and 'jeff'@'192.168.1.1' are separate accounts.

-- ============================================================
-- Creating Users
-- ============================================================

-- Create a user that can connect from any host.
-- CREATE USER 'trainer_app'@'%' IDENTIFIED BY 'strong_password_here';

-- Create a user restricted to localhost.
-- CREATE USER 'local_admin'@'localhost' IDENTIFIED BY 'admin_pass_here';

-- ============================================================
-- GRANT: Assigning Privileges
-- ============================================================

-- Syntax:
-- GRANT privilege_list ON database.table TO 'user'@'host';
--
-- Scope options:
--   *.*              -- all databases, all tables
--   training_db.*    -- all tables in training_db
--   training_db.bookings  -- one specific table

-- Read-only access to the whole training_db.
-- GRANT SELECT ON training_db.* TO 'trainer_app'@'%';

-- Full CRUD on a specific table.
-- GRANT SELECT, INSERT, UPDATE, DELETE ON training_db.bookings TO 'trainer_app'@'%';

-- All privileges on the entire database.
-- GRANT ALL PRIVILEGES ON training_db.* TO 'local_admin'@'localhost';

-- Column-level privileges: read-only on specific columns.
-- GRANT SELECT(first_name, last_name) ON training_db.delegates TO 'trainer_app'@'%';

-- GRANT and REVOKE take effect at once. FLUSH PRIVILEGES is only
-- needed after editing the mysql grant tables directly, which you
-- should not do.

-- ============================================================
-- Privilege Categories
-- ============================================================

-- Administrative:  ALL, GRANT OPTION, CREATE USER, SHOW DATABASES
-- DQL/DML:         SELECT, INSERT, UPDATE, DELETE, EXECUTE
-- DDL:             CREATE, ALTER, DROP, CREATE TEMPORARY TABLES

-- GRANT OPTION allows the user to grant their own privileges
-- to others. Use sparingly.

-- ============================================================
-- REVOKE: Removing Privileges
-- ============================================================

-- Syntax mirrors GRANT but uses FROM instead of TO.
-- REVOKE privilege_list ON database.table FROM 'user'@'host';

-- Remove write privileges.
-- REVOKE INSERT, UPDATE, DELETE ON training_db.bookings FROM 'trainer_app'@'%';

-- Remove all privileges on the database. This does not touch
-- grants made on single tables or columns (training_db.bookings,
-- the delegates columns above): revoke those separately.
-- REVOKE ALL PRIVILEGES ON training_db.* FROM 'trainer_app'@'%';

-- Remove every privilege at every level in one go.
-- REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'trainer_app'@'%';

-- ============================================================
-- Checking Privileges
-- ============================================================

-- See what a user can do.
-- SHOW GRANTS FOR 'trainer_app'@'%';

-- See current user and login user.
-- SELECT CURRENT_USER();
-- SELECT USER();

-- The login user (USER()) includes the actual hostname used
-- to connect. The current user (CURRENT_USER()) shows the
-- matched account entry from the mysql.user table.

-- ============================================================
-- Principle of Least Privilege
-- ============================================================

-- Give each user only the access they need:
--   Application user  -> SELECT, INSERT, UPDATE on specific tables
--   Reporting user    -> SELECT only
--   Admin             -> ALL PRIVILEGES (use sparingly)
--   CI/CD pipeline    -> DDL + DML on deployment schemas only

-- Never give application accounts GRANT or DROP privileges.
-- Never use the root account for application connections.

-- ============================================================
-- Dropping Users
-- ============================================================

-- DROP USER IF EXISTS 'trainer_app'@'%';

-- Note: all statements above are commented out to prevent
-- accidental execution. Uncomment and run individually
-- on your own MySQL instance.
