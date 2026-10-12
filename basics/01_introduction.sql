-- ============================================================
-- 01 Introduction to Relational Databases
-- ============================================================
-- What a relational database is, why we use them, and how
-- data is organised into tables, rows, and columns.
-- ============================================================

-- A relational database stores data in tables (relations).
-- Each table has:
--   Columns (fields) - define what data is stored
--   Rows (records)   - individual entries
--   Primary key      - uniquely identifies each row

-- Tables are linked through relationships using foreign keys.
-- This avoids duplicating data across the system.

-- ============================================================
-- Key Terminology
-- ============================================================

-- Database   - a collection of related tables
-- Table      - a structured set of rows and columns
-- Column     - a named attribute with a data type
-- Row        - a single record in a table
-- Primary Key (PK)  - unique identifier for each row
-- Foreign Key (FK)  - a column that references another table's PK
-- Schema     - the structure of the database (tables, columns, types, constraints)
-- Query      - a request for data, written in SQL

-- ============================================================
-- SQL Language Categories
-- ============================================================

-- DDL (Data Definition Language)  - CREATE, ALTER, DROP
-- DML (Data Manipulation Language) - INSERT, UPDATE, DELETE
-- DQL (Data Query Language)       - SELECT
-- DCL (Data Control Language)     - GRANT, REVOKE
-- TCL (Transaction Control)       - COMMIT, ROLLBACK, SAVEPOINT

-- ============================================================
-- Relational vs Non-Relational
-- ============================================================

-- Relational (SQL):       MySQL, PostgreSQL, SQL Server, SQLite
--   Structured, schema-enforced, ACID-compliant, uses SQL
--   Best for: transactional data, reporting, structured records

-- Non-Relational (NoSQL): MongoDB, DynamoDB, Redis, Cassandra
--   Flexible schema, document/key-value/graph models
--   Best for: unstructured data, high-volume writes, rapid prototyping

-- This course focuses on relational databases and SQL.

-- ============================================================
-- Getting Started
-- ============================================================

-- Run sample_data/setup.sql first to create the training_db
-- database with tables and sample records.

-- Select the database (without this, SHOW TABLES fails with
-- "No database selected"):
USE training_db;

-- To check your connection:
SELECT 'Connected to the database' AS status;

-- To see what tables exist:
SHOW TABLES;

-- To inspect a table's structure:
DESCRIBE trainers;
DESCRIBE courses;
