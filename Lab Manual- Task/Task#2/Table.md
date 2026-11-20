## Section-A — Create Database & Tables

```sql
-- Create and use the database
CREATE DATABASE UniversityDB;
USE UniversityDB;

-- Table 1: BIIT_Student
CREATE TABLE BIIT_Student (
    CNIC      VARCHAR(15) PRIMARY KEY,
    sName     VARCHAR(50),
    sAge      INT,
    sCity     VARCHAR(50),
    Semester  INT
);

-- Table 2: NUST_Student
CREATE TABLE NUST_Student (
    CNIC      VARCHAR(15) PRIMARY KEY,
    sName     VARCHAR(50),
    sAge      INT,
    sCity     VARCHAR(50),
    Semester  INT,
    phoneNo   VARCHAR(20)
);

-- Table 3: UAAR_Student
CREATE TABLE UAAR_Student (
    CNIC      VARCHAR(15) PRIMARY KEY,
    sName     VARCHAR(50),
    sAge      INT,
    CGPA      DECIMAL(3,2),
    sCity     VARCHAR(50),
    Semester  INT
);
```

##  Section-B — Insert Relevant Values

The data is carefully designed so that students exist in **only one**, **two**, or **all three** universities, allowing every query to produce meaningful results.

```sql
-- BIIT Students (7 records)
INSERT INTO BIIT_Student VALUES
('11111-1111111-1', 'Ali',    20, 'Islamabad',  3),
('22222-2222222-2', 'Sara',   21, 'Lahore',     4),
('33333-3333333-3', 'Ahmed',  22, 'Karachi',    5),
('44444-4444444-4', 'Fatima', 20, 'Rawalpindi', 2),
('55555-5555555-5', 'Usman',  23, 'Faisalabad', 6),
('66666-6666666-6', 'Hina',   21, 'Multan',     3),
('77777-7777777-7', 'Bilal',  22, 'Peshawar',   4);

-- NUST Students (6 records)
INSERT INTO NUST_Student VALUES
('22222-2222222-2', 'Sara',   21, 'Lahore',     4, '0300-1234567'),
('44444-4444444-4', 'Fatima', 20, 'Rawalpindi', 2, '0300-2345678'),
('55555-5555555-5', 'Usman',  23, 'Faisalabad', 6, '0300-3456789'),
('88888-8888888-8', 'Zain',   24, 'Quetta',     7, '0300-4567890'),
('99999-9999999-9', 'Ayesha', 20, 'Hyderabad',  3, '0300-5678901'),
('10101-0101010-1', 'Kamran', 22, 'Sialkot',    5, '0300-6789012');

-- UAAR Students (6 records)
INSERT INTO UAAR_Student VALUES
('33333-3333333-3', 'Ahmed',  22, 3.50, 'Karachi',    5),
('44444-4444444-4', 'Fatima', 20, 3.80, 'Rawalpindi', 2),
('77777-7777777-7', 'Bilal',  22, 3.20, 'Peshawar',   4),
('99999-9999999-9', 'Ayesha', 20, 3.60, 'Hyderabad',  3),
('12121-2121212-1', 'Nadia',  21, 3.90, 'Gujranwala', 6),
('13131-3131313-1', 'Tariq',  23, 3.40, 'Bahawalpur', 4);
```

##  Section-B — Insert Relevant Values

The data is carefully designed so that students exist in **only one**, **two**, or **all three** universities, allowing every query to produce meaningful results.

```sql
-- BIIT Students (7 records)
INSERT INTO BIIT_Student VALUES
('11111-1111111-1', 'Ali',    20, 'Islamabad',  3),
('22222-2222222-2', 'Sara',   21, 'Lahore',     4),
('33333-3333333-3', 'Ahmed',  22, 'Karachi',    5),
('44444-4444444-4', 'Fatima', 20, 'Rawalpindi', 2),
('55555-5555555-5', 'Usman',  23, 'Faisalabad', 6),
('66666-6666666-6', 'Hina',   21, 'Multan',     3),
('77777-7777777-7', 'Bilal',  22, 'Peshawar',   4);

-- NUST Students (6 records)
INSERT INTO NUST_Student VALUES
('22222-2222222-2', 'Sara',   21, 'Lahore',     4, '0300-1234567'),
('44444-4444444-4', 'Fatima', 20, 'Rawalpindi', 2, '0300-2345678'),
('55555-5555555-5', 'Usman',  23, 'Faisalabad', 6, '0300-3456789'),
('88888-8888888-8', 'Zain',   24, 'Quetta',     7, '0300-4567890'),
('99999-9999999-9', 'Ayesha', 20, 'Hyderabad',  3, '0300-5678901'),
('10101-0101010-1', 'Kamran', 22, 'Sialkot',    5, '0300-6789012');

-- UAAR Students (6 records)
INSERT INTO UAAR_Student VALUES
('33333-3333333-3', 'Ahmed',  22, 3.50, 'Karachi',    5),
('44444-4444444-4', 'Fatima', 20, 3.80, 'Rawalpindi', 2),
('77777-7777777-7', 'Bilal',  22, 3.20, 'Peshawar',   4),
('99999-9999999-9', 'Ayesha', 20, 3.60, 'Hyderabad',  3),
('12121-2121212-1', 'Nadia',  21, 3.90, 'Gujranwala', 6),
('13131-3131313-1', 'Tariq',  23, 3.40, 'Bahawalpur', 4);
```

