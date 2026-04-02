-- ============================================================
-- Sample Database Setup — Training Bookings System
-- ============================================================
-- A teaching database modelling a training company.
-- Trainers deliver courses to delegates via scheduled sessions.
--
-- Compatible with MySQL 8.0+. For SQLite, remove AUTO_INCREMENT
-- and use INTEGER PRIMARY KEY instead.
-- ============================================================

DROP DATABASE IF EXISTS training_db;
CREATE DATABASE training_db;
USE training_db;

-- ============================================================
-- Tables
-- ============================================================

CREATE TABLE trainers (
    trainer_id   INT PRIMARY KEY AUTO_INCREMENT,
    first_name   VARCHAR(50) NOT NULL,
    last_name    VARCHAR(50) NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE,
    speciality   VARCHAR(100),
    hire_date    DATE NOT NULL
);

CREATE TABLE courses (
    course_id    INT PRIMARY KEY AUTO_INCREMENT,
    course_code  VARCHAR(20) NOT NULL UNIQUE,
    title        VARCHAR(100) NOT NULL,
    duration_days INT NOT NULL DEFAULT 1,
    level        ENUM('beginner', 'intermediate', 'advanced') NOT NULL,
    price        DECIMAL(8,2) NOT NULL
);

CREATE TABLE delegates (
    delegate_id  INT PRIMARY KEY AUTO_INCREMENT,
    first_name   VARCHAR(50) NOT NULL,
    last_name    VARCHAR(50) NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE,
    company      VARCHAR(100),
    signup_date  DATE NOT NULL
);

CREATE TABLE sessions (
    session_id   INT PRIMARY KEY AUTO_INCREMENT,
    course_id    INT NOT NULL,
    trainer_id   INT NOT NULL,
    start_date   DATE NOT NULL,
    location     VARCHAR(100) DEFAULT 'Remote',
    max_capacity INT NOT NULL DEFAULT 12,
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    FOREIGN KEY (trainer_id) REFERENCES trainers(trainer_id)
);

CREATE TABLE bookings (
    booking_id   INT PRIMARY KEY AUTO_INCREMENT,
    session_id   INT NOT NULL,
    delegate_id  INT NOT NULL,
    booking_date DATE NOT NULL,
    status       ENUM('confirmed', 'cancelled', 'waitlisted') NOT NULL DEFAULT 'confirmed',
    FOREIGN KEY (session_id) REFERENCES sessions(session_id),
    FOREIGN KEY (delegate_id) REFERENCES delegates(delegate_id),
    UNIQUE (session_id, delegate_id)
);

-- ============================================================
-- Sample Data
-- ============================================================

INSERT INTO trainers (first_name, last_name, email, speciality, hire_date) VALUES
('Alice',   'Morgan',   'alice.morgan@training.co',   'Python, Data',           '2019-03-15'),
('Bob',     'Chen',     'bob.chen@training.co',       'Java, Spring',           '2020-06-01'),
('Carol',   'Okafor',   'carol.okafor@training.co',   'Azure, DevOps',          '2021-01-10'),
('Dave',    'Patel',    'dave.patel@training.co',      'C#, .NET',              '2018-09-22'),
('Eve',     'Santos',   'eve.santos@training.co',      'SQL, Databases',        '2022-04-05');

INSERT INTO courses (course_code, title, duration_days, level, price) VALUES
('PY101',  'Python Fundamentals',          3, 'beginner',      750.00),
('PY201',  'Applied Python',               2, 'intermediate', 650.00),
('JV101',  'Java Fundamentals',            3, 'beginner',      750.00),
('CS101',  'C# Fundamentals',              3, 'beginner',      750.00),
('AZ101',  'Azure Cloud Foundations',       2, 'beginner',      600.00),
('AZ201',  'Azure Data Engineering',        5, 'advanced',     1800.00),
('SQ101',  'SQL Fundamentals',             2, 'beginner',      500.00),
('SQ201',  'Advanced SQL',                 2, 'intermediate',  650.00),
('DO101',  'DevOps Essentials',            3, 'intermediate',  900.00),
('TF101',  'Terraform for Azure',          2, 'intermediate',  700.00);

INSERT INTO delegates (first_name, last_name, email, company, signup_date) VALUES
('James',    'Wilson',    'james.w@acme.com',        'Acme Corp',      '2024-01-10'),
('Sarah',    'Brown',     'sarah.b@globex.com',      'Globex Inc',     '2024-01-15'),
('Michael',  'Taylor',    'michael.t@initech.com',   'Initech',        '2024-02-01'),
('Emma',     'Davis',     'emma.d@umbrella.com',     'Umbrella Corp',  '2024-02-14'),
('Oliver',   'Anderson',  'oliver.a@wayne.com',      'Wayne Enterprises', '2024-03-01'),
('Sophie',   'Thomas',    'sophie.t@stark.com',      'Stark Industries',  '2024-03-10'),
('Daniel',   'Jackson',   'daniel.j@acme.com',       'Acme Corp',      '2024-03-20'),
('Lucy',     'White',     'lucy.w@globex.com',       'Globex Inc',     '2024-04-01'),
('Harry',    'Martin',    'harry.m@initech.com',     'Initech',        '2024-04-15'),
('Grace',    'Lee',       'grace.l@wayne.com',       'Wayne Enterprises', '2024-05-01'),
('Noah',     'Harris',    'noah.h@umbrella.com',     'Umbrella Corp',  '2024-05-10'),
('Isla',     'Clark',     'isla.c@stark.com',        'Stark Industries',  '2024-05-20');

INSERT INTO sessions (course_id, trainer_id, start_date, location, max_capacity) VALUES
(1,  1, '2024-06-03', 'London',    10),
(1,  1, '2024-07-15', 'Remote',    15),
(2,  1, '2024-08-05', 'Manchester', 8),
(3,  2, '2024-06-10', 'London',    10),
(4,  4, '2024-06-17', 'Remote',    12),
(5,  3, '2024-07-01', 'Birmingham', 10),
(6,  3, '2024-07-22', 'London',     8),
(7,  5, '2024-08-12', 'Remote',    15),
(8,  5, '2024-09-02', 'London',    10),
(9,  3, '2024-09-16', 'Remote',    12),
(10, 3, '2024-10-07', 'Manchester', 10);

INSERT INTO bookings (session_id, delegate_id, booking_date, status) VALUES
(1, 1,  '2024-05-01', 'confirmed'),
(1, 2,  '2024-05-03', 'confirmed'),
(1, 3,  '2024-05-05', 'confirmed'),
(1, 4,  '2024-05-10', 'cancelled'),
(2, 5,  '2024-06-01', 'confirmed'),
(2, 6,  '2024-06-05', 'confirmed'),
(2, 7,  '2024-06-10', 'confirmed'),
(3, 1,  '2024-07-01', 'confirmed'),
(3, 8,  '2024-07-05', 'confirmed'),
(4, 2,  '2024-05-15', 'confirmed'),
(4, 9,  '2024-05-20', 'confirmed'),
(5, 3,  '2024-05-25', 'confirmed'),
(5, 10, '2024-06-01', 'waitlisted'),
(6, 4,  '2024-06-10', 'confirmed'),
(6, 11, '2024-06-15', 'confirmed'),
(7, 5,  '2024-06-20', 'confirmed'),
(7, 12, '2024-06-25', 'confirmed'),
(8, 1,  '2024-07-10', 'confirmed'),
(8, 6,  '2024-07-15', 'confirmed'),
(8, 9,  '2024-07-20', 'confirmed'),
(9, 2,  '2024-08-01', 'confirmed'),
(9, 7,  '2024-08-05', 'confirmed'),
(9, 10, '2024-08-10', 'confirmed'),
(10, 3, '2024-08-15', 'confirmed'),
(10, 8, '2024-08-20', 'confirmed');
