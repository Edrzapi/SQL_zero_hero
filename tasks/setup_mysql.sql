-- ============================================================
-- Library database for the SQL tasks (MySQL 8 only)
-- ============================================================
-- Creates a fresh `library` database from the shared schema and
-- sample data. Run it from the repository root before each task
-- file, so every task starts from the same data:
--
--   mysql -u your_user -p < tasks/setup_mysql.sql
--
-- SOURCE is a command of the mysql client, so this file does not
-- run in other tools. In MySQL Workbench, run the three lines
-- below, then open and run tasks/data/schema.sql and
-- tasks/data/seed.sql.
-- SQLite needs none of this: tasks/run_sql.py builds the database
-- in memory every time.
-- ============================================================

DROP DATABASE IF EXISTS library;
CREATE DATABASE library;
USE library;

SOURCE tasks/data/schema.sql
SOURCE tasks/data/seed.sql
