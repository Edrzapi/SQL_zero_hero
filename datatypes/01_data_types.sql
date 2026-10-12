-- ============================================================
-- Data Types and Constraints
-- ============================================================
-- Understanding what types of data each column can hold,
-- and how constraints enforce data integrity.
-- ============================================================

-- ============================================================
-- Numeric Types
-- ============================================================

-- INT          - whole numbers (-2B to 2B)
-- BIGINT       - large integers
-- DECIMAL(p,s) - exact precision (p = total digits, s = after decimal)
-- FLOAT/DOUBLE - approximate floating point (avoid for money)

-- For currency, always use DECIMAL:
--   price DECIMAL(8,2)  ->  up to 999,999.99

-- ============================================================
-- Text Types
-- ============================================================

-- CHAR(n)      - fixed-length string (padded with spaces)
-- VARCHAR(n)   - variable-length string (up to n characters)
-- TEXT         - large text blocks (up to 64 KB in MySQL;
--                MEDIUMTEXT 16 MB, LONGTEXT 4 GB)
-- ENUM(...)    - one value from a predefined list

-- VARCHAR(100) is the most common choice for names, emails, etc.

-- ============================================================
-- Date and Time Types
-- ============================================================

-- DATE         - 'YYYY-MM-DD'
-- TIME         - 'HH:MM:SS'
-- DATETIME     - 'YYYY-MM-DD HH:MM:SS'
-- TIMESTAMP    - like DATETIME, but stored in UTC and limited to
--                1970 to 2038. In MySQL 8 it only fills or updates
--                itself when declared with DEFAULT CURRENT_TIMESTAMP
--                and ON UPDATE CURRENT_TIMESTAMP

-- ============================================================
-- Boolean
-- ============================================================

-- BOOLEAN / BOOL - stored as TINYINT(1) in MySQL
--   TRUE = 1, FALSE = 0

-- ============================================================
-- Constraints
-- ============================================================

-- NOT NULL       - column cannot be empty
-- UNIQUE         - no duplicate values in the column
-- DEFAULT        - fallback value if none provided
-- PRIMARY KEY    - NOT NULL + UNIQUE, identifies each row
-- FOREIGN KEY    - links to another table's primary key
-- AUTO_INCREMENT - automatically assigns the next integer
-- CHECK          - validates a condition (MySQL 8.0.16+)

-- ============================================================
-- Example: Table with Constraints
-- ============================================================

-- CREATE TABLE products (
--     product_id   INT PRIMARY KEY AUTO_INCREMENT,
--     name         VARCHAR(100) NOT NULL,
--     sku          VARCHAR(20) NOT NULL UNIQUE,
--     price        DECIMAL(8,2) NOT NULL CHECK (price >= 0),
--     category     ENUM('hardware', 'software', 'service') NOT NULL,
--     in_stock     BOOLEAN DEFAULT TRUE,
--     created_at   DATETIME DEFAULT CURRENT_TIMESTAMP
-- );

-- The constraints above guarantee:
--   Every product has an auto-assigned ID
--   Name is always provided
--   SKU is unique across all products
--   Price cannot be negative
--   Category must be one of three values
--   New products default to in-stock
--   Created timestamp is set automatically
