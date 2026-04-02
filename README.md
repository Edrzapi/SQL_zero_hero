# SQL Zero to Hero

A structured teaching repository covering SQL from first queries through to window functions, normalisation, and transaction control. Each module is a runnable SQL file with inline commentary. Part of the Zero to Hero course family.

---

## Who Is This For?

- Developers or analysts learning SQL for the first time
- Delegates on instructor-led SQL or data fundamentals courses
- Anyone who needs to query, design, or manage relational databases

No prior SQL experience is assumed. Basic understanding of what a database is helps.

---

## Prerequisites

| Tool  | Minimum Version |
|-------|----------------|
| MySQL | 8.0+           |

```bash
mysql --version
```

Any MySQL-compatible client works — MySQL Workbench, DBeaver, CLI, or a cloud instance.

---

## Getting Started

```bash
# Clone the repository
git clone git@github.com:Edrzapi/SQL_zero_hero.git
cd SQL_zero_hero

# Connect to your MySQL instance and run the setup script
mysql -u your_user -p < sample_data/setup.sql
```

This creates the `training_db` database with 5 tables and sample data. All module files use this database.

---

## Repository Structure

```
├── basics/               # What SQL is, terminology, language categories
├── datatypes/             # Data types and constraints
├── ddl/                   # CREATE, ALTER, DROP
├── dml/                   # INSERT, UPDATE, DELETE
├── dql/                   # SELECT, WHERE, ORDER BY, LIMIT
├── aggregation/           # COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING
├── joins/                 # INNER, LEFT, RIGHT, SELF, UNION
├── subqueries/            # Nested queries, derived tables, views
├── normalisation/         # 1NF, 2NF, 3NF
├── dcl/                   # Users, privileges, GRANT, REVOKE
├── transactions/          # COMMIT, ROLLBACK, SAVEPOINT, ACID
├── window_functions/      # RANK, ROW_NUMBER, LAG, LEAD, NTILE
├── sample_data/           # Setup script with training database schema
└── tasks/                 # Exercises and solutions (in development)
```

---

## Topics Covered

### Foundations

- **Introduction** — Relational databases, tables, keys, SQL language categories.
- **Data Types** — Numeric, text, date/time, boolean types. Constraints: NOT NULL, UNIQUE, DEFAULT, PRIMARY KEY, FOREIGN KEY, CHECK.

### Schema Management (DDL)

- **CREATE, ALTER, DROP** — Building and modifying tables, foreign key relationships, TRUNCATE vs DELETE.

### Data Operations (DML)

- **INSERT, UPDATE, DELETE** — Adding, modifying, and removing records. Safe practices.

### Querying (DQL)

- **SELECT** — Column selection, aliasing, calculated fields, DISTINCT.
- **WHERE** — Filtering with comparison, BETWEEN, IN, LIKE, IS NULL, AND/OR.
- **ORDER BY, LIMIT** — Sorting and pagination.

### Analysis

- **Aggregate Functions** — COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING.
- **Joins** — INNER, LEFT, RIGHT, self joins, multi-table joins, UNION.
- **Subqueries and Views** — Nested SELECT, derived tables, correlated subqueries, EXISTS, CREATE VIEW.
- **Window Functions** — ROW_NUMBER, RANK, DENSE_RANK, NTILE, LAG, LEAD, FIRST_VALUE, running totals, PARTITION BY.

### Design and Administration

- **Normalisation** — 1NF, 2NF, 3NF with practical examples. When to denormalise.
- **Transactions** — COMMIT, ROLLBACK, SAVEPOINT, ACID principles.
- **Users and Privileges** — GRANT, REVOKE, principle of least privilege.

---

## Teaching Approach

- Each module is a standalone SQL file you can run top to bottom
- Concepts are explained in comments alongside working queries
- All examples use the same `training_db` database for consistency
- Topics progress from basic SELECT through to advanced window functions
- No ORMs, no frameworks — pure SQL

---

## Tech Stack

| Technology | Purpose |
|------------|---------|
| MySQL 8.0+ | Database engine |
| SQL        | Query language |

Compatible with most MySQL clients. Queries use standard SQL where possible — notes are included where MySQL-specific syntax is used.

---

## What's Next?

This course covers SQL fundamentals through advanced querying. For the same structured approach applied to programming languages, see the companion repositories:

- [Python Zero to Hero](https://github.com/Edrzapi/Python_zero_hero)
- [Java Zero to Hero](https://github.com/Edrzapi/Java_zero_hero)
- [C# Zero to Hero](https://github.com/Edrzapi/CS_zero_hero)
