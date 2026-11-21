

## 📋 Prerequisite: Create Tables & Log Table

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

-- Enrollment Table
CREATE TABLE IF NOT EXISTS Enrollment (
    regNo         INT,
    cCode         VARCHAR(10),
    semester      INT,
    quality_points DECIMAL(3,2),
    Grade         VARCHAR(2),
    PRIMARY KEY (regNo, cCode)
);

-- ==========================================
-- LOG TABLE: Used by triggers to "display" output
-- ==========================================
DROP TABLE IF EXISTS trigger_log;
CREATE TABLE trigger_log (
    log_id       INT AUTO_INCREMENT PRIMARY KEY,
    trigger_name VARCHAR(50),
    message      VARCHAR(255),
    log_time     TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

---

##  Trigger 1: Display All Student Data After Insert

Since MySQL triggers can't `SELECT` directly, we log the inserted student's data into `trigger_log`, and also store all current student records for "display".

```sql
DROP TRIGGER IF EXISTS trg_Student_AfterInsert;

DELIMITER //

CREATE TRIGGER trg_Student_AfterInsert
AFTER INSERT ON Student
FOR EACH ROW
BEGIN
    -- Log the newly inserted student
    INSERT INTO trigger_log (trigger_name, message)
    VALUES (
        'trg_Student_AfterInsert',
        CONCAT('New Student Inserted -> regNo: ', NEW.regNo, 
               ', Name: ', NEW.sName, 
               ', City: ', NEW.sCity, 
               ', CGPA: ', NEW.sCGPA, 
               ', Age: ', NEW.sAge)
    );
    
    -- Log a message indicating all student data is available
    INSERT INTO trigger_log (trigger_name, message)
    VALUES ('trg_Student_AfterInsert', '--- All Student Data Displayed Below ---');
END //

DELIMITER ;
```

**Test & View Output:**
```sql
INSERT INTO Student VALUES (101, 'Ali', 'Islamabad', 3.50, 20);
INSERT INTO Student VALUES (102, 'Sara', 'Lahore', 3.80, 21);

-- View the "displayed" data
SELECT * FROM trigger_log WHERE trigger_name = 'trg_Student_AfterInsert';
SELECT * FROM Student;  -- All current student data
```

**Expected Output:**
```text
+--------+---------------------------+-----------------------------------------------------+---------------------+
| log_id | trigger_name              | message                                             | log_time            |
+--------+---------------------------+-----------------------------------------------------+---------------------+
| 1      | trg_Student_AfterInsert   | New Student Inserted -> regNo: 101, Name: Ali...    | 2026-11-21 10:00:00 |
| 2      | trg_Student_AfterInsert   | --- All Student Data Displayed Below ---            | 2026-11-21 10:00:00 |
| 3      | trg_Student_AfterInsert   | New Student Inserted -> regNo: 102, Name: Sara...   | 2026-11-21 10:00:05 |
| 4      | trg_Student_AfterInsert   | --- All Student Data Displayed Below ---            | 2026-11-21 10:00:05 |
+--------+---------------------------+-----------------------------------------------------+---------------------+
```

---

##  Trigger 2: Delete All Course Data When Count Reaches 10

```sql
DROP TRIGGER IF EXISTS trg_Course_AfterInsert;

DELIMITER //

CREATE TRIGGER trg_Course_AfterInsert
AFTER INSERT ON Course
FOR EACH ROW
BEGIN
    DECLARE total_courses INT;
    
    -- Count total records in Course table
    SELECT COUNT(*) INTO total_courses FROM Course;
    
    -- If count reaches 10, delete all records
    IF total_courses >= 10 THEN
        DELETE FROM Course;
        
        INSERT INTO trigger_log (trigger_name, message)
        VALUES ('trg_Course_AfterInsert', 
                'Course limit (10) reached! All course records have been deleted.');
    END IF;
END //

DELIMITER ;
```

**Test & View Output:**
```sql
-- Insert 10 courses
INSERT INTO Course VALUES 
('CS101', 'Programming', 3), ('CS102', 'OOP', 3), ('CS103', 'DSA', 4),
('CS104', 'DBMS', 3), ('CS105', 'Networks', 3), ('CS106', 'OS', 3),
('CS107', 'AI', 4), ('CS108', 'SE', 3), ('CS109', 'Web', 3),
('CS110', 'Mobile', 3);  -- This 10th insert triggers deletion

-- View log
SELECT * FROM trigger_log WHERE trigger_name = 'trg_Course_AfterInsert';

-- Verify course table is empty
SELECT COUNT(*) AS Total_Courses FROM Course;
```

**Expected Output:**
```text
-- Log message:
| Course limit (10) reached! All course records have been deleted. |

-- Total Courses:
+---------------+
| Total_Courses |
+---------------+
| 0             |
+---------------+
```

---

##  Trigger 3: Display All Enrollment Data After Delete

```sql
DROP TRIGGER IF EXISTS trg_Enrollment_AfterDelete;

DELIMITER //

CREATE TRIGGER trg_Enrollment_AfterDelete
AFTER DELETE ON Enrollment
FOR EACH ROW
BEGIN
    -- Log the deleted record
    INSERT INTO trigger_log (trigger_name, message)
    VALUES (
        'trg_Enrollment_AfterDelete',
        CONCAT('Deleted Enrollment -> regNo: ', OLD.regNo, 
               ', cCode: ', OLD.cCode, 
               ', Semester: ', OLD.semester, 
               ', Grade: ', OLD.Grade)
    );
    
    -- Log that all remaining Enrollment data is displayed
    INSERT INTO trigger_log (trigger_name, message)
    VALUES ('trg_Enrollment_AfterDelete', '--- Remaining Enrollment Data Displayed Below ---');
END //

DELIMITER ;
```

**Test & View Output:**
```sql
-- Insert sample enrollment data
INSERT INTO Enrollment VALUES 
(101, 'CS101', 3, 4.00, 'A'),
(101, 'CS102', 3, 3.67, 'B+'),
(102, 'CS101', 4, 4.00, 'A');

-- Delete one record
DELETE FROM Enrollment WHERE regNo = 101 AND cCode = 'CS102';

-- View log
SELECT * FROM trigger_log WHERE trigger_name = 'trg_Enrollment_AfterDelete';

-- View remaining enrollment data
SELECT * FROM Enrollment;
```

**Expected Output:**
```text
+--------+-------------------------------+------------------------------------------------------+
| log_id | trigger_name                  | message                                              |
+--------+-------------------------------+------------------------------------------------------+
| 1      | trg_Enrollment_AfterDelete    | Deleted Enrollment -> regNo: 101, cCode: CS102...    |
| 2      | trg_Enrollment_AfterDelete    | --- Remaining Enrollment Data Displayed Below ---    |
+--------+-------------------------------+------------------------------------------------------+

-- Remaining Enrollment:
+-------+-------+----------+----------------+-------+
| regNo | cCode | semester | quality_points | Grade |
+-------+-------+----------+----------------+-------+
| 101   | CS101 | 3        | 4.00           | A     |
| 102   | CS101 | 4        | 4.00           | A     |
+-------+-------+----------+----------------+-------+
```

---

##  Trigger 4: Display Student Data on Every 10th Insertion

```sql
DROP TRIGGER IF EXISTS trg_Student_Every10thInsert;

DELIMITER //

CREATE TRIGGER trg_Student_Every10thInsert
AFTER INSERT ON Student
FOR EACH ROW
BEGIN
    DECLARE total_students INT;
    
    -- Count total students
    SELECT COUNT(*) INTO total_students FROM Student;
    
    -- Check if current count is divisible by 10
    IF total_students % 10 = 0 THEN
        INSERT INTO trigger_log (trigger_name, message)
        VALUES (
            'trg_Student_Every10thInsert',
            CONCAT('*** 10th Insertion Milestone! Total Students: ', total_students, ' ***')
        );
        
        INSERT INTO trigger_log (trigger_name, message)
        VALUES ('trg_Student_Every10thInsert', '--- Displaying All Student Data ---');
    END IF;
END //

DELIMITER ;
```

**Test & View Output:**
```sql
-- Clear existing student data for clean test
DELETE FROM Student;
DELETE FROM trigger_log WHERE trigger_name = 'trg_Student_Every10thInsert';

-- Insert 10 students (trigger fires on the 10th)
INSERT INTO Student VALUES 
(1, 'S1', 'City1', 3.0, 20), (2, 'S2', 'City2', 3.1, 21),
(3, 'S3', 'City3', 3.2, 20), (4, 'S4', 'City4', 3.3, 22),
(5, 'S5', 'City5', 3.4, 21), (6, 'S6', 'City6', 3.5, 20),
(7, 'S7', 'City7', 3.6, 22), (8, 'S8', 'City8', 3.7, 21),
(9, 'S9', 'City9', 3.8, 20), (10, 'S10', 'City10', 3.9, 22);

-- View log (should show milestone message)
SELECT * FROM trigger_log WHERE trigger_name = 'trg_Student_Every10thInsert';

-- View all student data
SELECT * FROM Student;
```

**Expected Output:**
```text
+--------+-------------------------------+---------------------------------------------------+
| log_id | trigger_name                  | message                                           |
+--------+-------------------------------+---------------------------------------------------+
| 1      | trg_Student_Every10thInsert   | *** 10th Insertion Milestone! Total Students: 10 *** |
| 2      | trg_Student_Every10thInsert   | --- Displaying All Student Data ---               |
+--------+-------------------------------+---------------------------------------------------+
```

---

##  Trigger 5: Check Age After Insert, Delete Students Above 25

> **MySQL Limitation:** You **cannot modify the same table** inside a trigger that fired on it (mutating table error). The correct MySQL approach is to use a **BEFORE INSERT** trigger with `SIGNAL` to **reject** invalid ages. I'll also provide an alternative using a cleanup procedure.

### **Approach A: BEFORE INSERT with SIGNAL (Recommended)**

```sql
DROP TRIGGER IF EXISTS trg_Student_BeforeInsert_AgeCheck;

DELIMITER //

CREATE TRIGGER trg_Student_BeforeInsert_AgeCheck
BEFORE INSERT ON Student
FOR EACH ROW
BEGIN
    -- Check if age is above 25
    IF NEW.sAge > 25 THEN
        -- Reject the insertion with an error message
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERROR: Student age cannot be above 25! Insertion rejected.';
    END IF;
END //

DELIMITER ;
```

### **Approach B: Cleanup Procedure (Alternative for "delete existing")**

If the requirement is to **delete existing students** above 25 after an insert, use this procedure (since triggers can't modify the same table):

```sql
DROP PROCEDURE IF EXISTS CleanupOldStudents;

DELIMITER //

CREATE PROCEDURE CleanupOldStudents()
BEGIN
    -- Delete students with age > 25
    DELETE FROM Student WHERE sAge > 25;
    
    -- Log the cleanup
    INSERT INTO trigger_log (trigger_name, message)
    VALUES ('CleanupOldStudents', 'All students above age 25 have been deleted.');
END //

DELIMITER ;
```

**Test & View Output:**
```sql
--  Valid insertion (age 22)
INSERT INTO Student VALUES (201, 'Young Student', 'Islamabad', 3.5, 22);

--  Invalid insertion (age 28) - Will be rejected
INSERT INTO Student VALUES (202, 'Old Student', 'Lahore', 3.5, 28);

-- View log
SELECT * FROM trigger_log;
```

**Expected Output:**
```text
-- For valid insertion:
Query OK, 1 row affected

-- For invalid insertion:
ERROR 1644 (45000): ERROR: Student age cannot be above 25! Insertion rejected.
```

---

##  Summary Table

| Trigger | Event | Action |
|---------|-------|--------|
| 1 | AFTER INSERT on Student | Logs new student + indicates all data displayed |
| 2 | AFTER INSERT on Course | Deletes all courses when count ≥ 10 |
| 3 | AFTER DELETE on Enrollment | Logs deleted record + remaining data |
| 4 | AFTER INSERT on Student | Logs milestone on every 10th insertion |
| 5 | BEFORE INSERT on Student | Rejects students with age > 25 |

