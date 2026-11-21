
## 📋 Prerequisite: Create Tables

```sql
CREATE DATABASE IF NOT EXISTS UniversityDB;
USE UniversityDB;

-- Student Table
CREATE TABLE IF NOT EXISTS Student (
    regNo    INT PRIMARY KEY,
    sName    VARCHAR(50),
    sCity    VARCHAR(50),
    sCGPA    DECIMAL(3,2),
    sAge     INT
);

-- Course Table
CREATE TABLE IF NOT EXISTS Course (
    cCode        VARCHAR(10) PRIMARY KEY,
    cName        VARCHAR(50),
    credit_hours INT
);

-- Enrollment Table (Composite PK will be enforced in the procedure)
CREATE TABLE IF NOT EXISTS Enrollment (
    regNo    INT,
    cCode    VARCHAR(10),
    semester INT,
    Grade    VARCHAR(2),
    PRIMARY KEY (regNo, cCode)
);

-- Sample data for testing
INSERT INTO Course VALUES 
('CS101', 'Programming Fundamentals', 3),
('CS201', 'Data Structures', 4),
('MT101', 'Calculus', 3);

INSERT INTO Student VALUES 
(101, 'Ali', 'Islamabad', 3.50, 20),
(102, 'Sara', 'Lahore', 3.80, 21);
```

---

## ✅ Query 1: Multiplication Table up to 10

```sql
-- Drop procedure if it already exists
DROP PROCEDURE IF EXISTS PrintTable;

DELIMITER //

-- Create stored procedure that takes one integer argument
CREATE PROCEDURE PrintTable(IN num INT)
BEGIN
    -- Declare counter variable
    DECLARE counter INT DEFAULT 1;
    
    -- Create temporary table to display output
    DROP TEMPORARY TABLE IF EXISTS TempTable;
    CREATE TEMPORARY TABLE TempTable (Result VARCHAR(50));
    
    -- Loop from 1 to 10
    WHILE counter <= 10 DO
        -- Insert formatted multiplication line
        INSERT INTO TempTable (Result) 
        VALUES (CONCAT(num, ' x ', counter, ' = ', num * counter));
        
        SET counter = counter + 1;
    END WHILE;
    
    -- Display the table
    SELECT Result AS `Multiplication Table` FROM TempTable;
    
    -- Clean up
    DROP TEMPORARY TABLE TempTable;
END //

DELIMITER ;

-- Execute the procedure with argument 7
CALL PrintTable(7);
```

**Expected Output:**
```text
+----------------------+
| Multiplication Table |
+----------------------+
| 7 x 1 = 7            |
| 7 x 2 = 14           |
| 7 x 3 = 21           |
| 7 x 4 = 28           |
| 7 x 5 = 35           |
| 7 x 6 = 42           |
| 7 x 7 = 49           |
| 7 x 8 = 56           |
| 7 x 9 = 63           |
| 7 x 10 = 70          |
+----------------------+
```

---

## Query 2: Multiplication Table with Two Arguments

```sql
DROP PROCEDURE IF EXISTS PrintCustomTable;

DELIMITER //

-- Procedure takes two arguments: number and limit
CREATE PROCEDURE PrintCustomTable(IN num INT, IN limit_val INT)
BEGIN
    DECLARE counter INT DEFAULT 1;
    
    DROP TEMPORARY TABLE IF EXISTS TempTable;
    CREATE TEMPORARY TABLE TempTable (Result VARCHAR(50));
    
    -- Loop from 1 to the second argument value
    WHILE counter <= limit_val DO
        INSERT INTO TempTable (Result) 
        VALUES (CONCAT(num, ' x ', counter, ' = ', num * counter));
        
        SET counter = counter + 1;
    END WHILE;
    
    SELECT Result AS `Custom Table` FROM TempTable;
    DROP TEMPORARY TABLE TempTable;
END //

DELIMITER ;

-- Execute: Table of 5 from 1 to 7
CALL PrintCustomTable(5, 7);
```

**Expected Output:**
```text
+--------------+
| Custom Table |
+--------------+
| 5 x 1 = 5    |
| 5 x 2 = 10   |
| 5 x 3 = 15   |
| 5 x 4 = 20   |
| 5 x 5 = 25   |
| 5 x 6 = 30   |
| 5 x 7 = 35   |
+--------------+
```

---

##  Query 3: Insert into Student with Manual Constraints

```sql
DROP PROCEDURE IF EXISTS InsertStudent;

DELIMITER //

CREATE PROCEDURE InsertStudent(
    IN p_regNo INT,
    IN p_sName VARCHAR(50),
    IN p_sCity VARCHAR(50),
    IN p_sCGPA DECIMAL(3,2),
    IN p_sAge  INT
)
BEGIN
    -- Variable to hold count for validation
    DECLARE reg_count INT;
    
    -- ==========================================
    -- CONSTRAINT a: regNo must not repeat
    -- ==========================================
    SELECT COUNT(*) INTO reg_count FROM Student WHERE regNo = p_regNo;
    IF reg_count > 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'ERROR: regNo already exists!';
    END IF;
    
    -- ==========================================
    -- CONSTRAINT b: sCGPA must be between 0.0 and 4.0
    -- ==========================================
    IF p_sCGPA < 0.0 OR p_sCGPA > 4.0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'ERROR: sCGPA must be between 0.0 and 4.0!';
    END IF;
    
    -- ==========================================
    -- CONSTRAINT c: sAge must be between 18 and 25
    -- ==========================================
    IF p_sAge < 18 OR p_sAge > 25 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'ERROR: sAge must be between 18 and 25!';
    END IF;
    
    -- If all constraints pass, insert the record
    INSERT INTO Student (regNo, sName, sCity, sCGPA, sAge)
    VALUES (p_regNo, p_sName, p_sCity, p_sCGPA, p_sAge);
    
    SELECT 'Student inserted successfully!' AS Status;
END //

DELIMITER ;

--  Test Case 1: Valid insertion
CALL InsertStudent(103, 'Ahmed', 'Karachi', 3.25, 22);

--  Test Case 2: Duplicate regNo (will throw error)
-- CALL InsertStudent(103, 'Hina', 'Lahore', 3.50, 20);

--  Test Case 3: Invalid CGPA (will throw error)
-- CALL InsertStudent(104, 'Hina', 'Lahore', 4.50, 20);

--  Test Case 4: Invalid Age (will throw error)
-- CALL InsertStudent(104, 'Hina', 'Lahore', 3.50, 30);
```

**Expected Output (Valid Case):**
```text
+------------------------------+
| Status                       |
+------------------------------+
| Student inserted successfully! |
+------------------------------+
```

**Expected Output (Invalid CGPA Case):**
```text
ERROR 1644 (45000): ERROR: sCGPA must be between 0.0 and 4.0!
```

---

##  Query 4: Insert into Enrollment with PK & FK Constraints

```sql
DROP PROCEDURE IF EXISTS InsertEnrollment;

DELIMITER //

CREATE PROCEDURE InsertEnrollment(
    IN p_regNo   INT,
    IN p_cCode   VARCHAR(10),
    IN p_semester INT,
    IN p_Grade   VARCHAR(2)
)
BEGIN
    -- Variables for validation
    DECLARE pk_count INT;
    DECLARE student_count INT;
    DECLARE course_count INT;
    
    -- ==========================================
    -- CONSTRAINT a: Composite Primary Key (regNo, cCode) must not repeat
    -- ==========================================
    SELECT COUNT(*) INTO pk_count 
    FROM Enrollment 
    WHERE regNo = p_regNo AND cCode = p_cCode;
    
    IF pk_count > 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'ERROR: This student is already enrolled in this course! (PK violation)';
    END IF;
    
    -- ==========================================
    -- CONSTRAINT b: regNo must exist in Student table (FK)
    -- ==========================================
    SELECT COUNT(*) INTO student_count 
    FROM Student 
    WHERE regNo = p_regNo;
    
    IF student_count = 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'ERROR: Invalid regNo! Student does not exist. (FK violation)';
    END IF;
    
    -- ==========================================
    -- CONSTRAINT b: cCode must exist in Course table (FK)
    -- ==========================================
    SELECT COUNT(*) INTO course_count 
    FROM Course 
    WHERE cCode = p_cCode;
    
    IF course_count = 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'ERROR: Invalid cCode! Course does not exist. (FK violation)';
    END IF;
    
    -- If all constraints pass, insert the record
    INSERT INTO Enrollment (regNo, cCode, semester, Grade)
    VALUES (p_regNo, p_cCode, p_semester, p_Grade);
    
    SELECT 'Enrollment added successfully!' AS Status;
END //

DELIMITER ;

--  Test Case 1: Valid enrollment
CALL InsertEnrollment(101, 'CS101', 3, 'A');
CALL InsertEnrollment(101, 'CS201', 3, 'B+');
CALL InsertEnrollment(102, 'CS101', 4, 'A-');

--  Test Case 2: Duplicate enrollment (PK violation)
-- CALL InsertEnrollment(101, 'CS101', 3, 'A');

--  Test Case 3: Invalid student (FK violation)
-- CALL InsertEnrollment(999, 'CS101', 3, 'A');

--  Test Case 4: Invalid course (FK violation)
-- CALL InsertEnrollment(101, 'CS999', 3, 'A');
```

**Expected Output (Valid Case):**
```text
+--------------------------------+
| Status                         |
+--------------------------------+
| Enrollment added successfully! |
+--------------------------------+
```

**Expected Output (FK Violation):**
```text
ERROR 1644 (45000): ERROR: Invalid regNo! Student does not exist. (FK violation)
```

---

##  Query 5: Display Student Name and Grades by regNo

```sql
DROP PROCEDURE IF EXISTS ShowStudentGrades;

DELIMITER //

-- Procedure takes regNo and displays student name with course grades
CREATE PROCEDURE ShowStudentGrades(IN p_regNo INT)
BEGIN
    -- Variable to check if student exists
    DECLARE student_exists INT;
    
    -- Check if student exists
    SELECT COUNT(*) INTO student_exists FROM Student WHERE regNo = p_regNo;
    
    IF student_exists = 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'ERROR: Student not found with this regNo!';
    END IF;
    
    -- Display student name and grades in each enrolled course
    SELECT 
        s.sName    AS `Student Name`,
        c.cName    AS `Course Name`,
        e.semester AS `Semester`,
        e.Grade    AS `Grade`
    FROM Student s
    INNER JOIN Enrollment e ON s.regNo = e.regNo
    INNER JOIN Course c     ON e.cCode = c.cCode
    WHERE s.regNo = p_regNo;
END //

DELIMITER ;

-- Execute for student with regNo 101
CALL ShowStudentGrades(101);
```

**Expected Output:**
```text
+--------------+--------------------------+----------+-------+
| Student Name | Course Name              | Semester | Grade |
+--------------+--------------------------+----------+-------+
| Ali          | Programming Fundamentals | 3        | A     |
| Ali          | Data Structures          | 3        | B+    |
+--------------+--------------------------+----------+-------+
```

---

##  Summary Table

| Query | Purpose | Key Feature |
|-------|---------|-------------|
| 1 | Table up to 10 | Single argument, `WHILE` loop |
| 2 | Custom table range | Two arguments, dynamic limit |
| 3 | Insert Student | 3 manual constraints via `SIGNAL` |
| 4 | Insert Enrollment | Composite PK + 2 FK validations |
| 5 | Show grades | `JOIN` across 3 tables |

