
### Prerequisite: Table Setup 
```sql
CREATE DATABASE IF NOT EXISTS JoinDB;
USE JoinDB;

CREATE TABLE IF NOT EXISTS Student (
    regNo INT PRIMARY KEY, sName VARCHAR(50), sCity VARCHAR(50), sCGPA DECIMAL(3,2), sAge INT
);
CREATE TABLE IF NOT EXISTS Course (
    cCode VARCHAR(10) PRIMARY KEY, cName VARCHAR(50), credit_hours INT
);
CREATE TABLE IF NOT EXISTS Enrollment (
    regNo INT, cCode VARCHAR(10), semester INT, Grade VARCHAR(2), 
    PRIMARY KEY(regNo, cCode)
);
```

---

### Part 1: JOIN Queries

#### **1. Display names of all those students who have "A" grades.**
*Uses `INNER JOIN` to find students who exist in the Enrollment table with an 'A' grade.*
```sql
SELECT s.sName 
FROM Student s
INNER JOIN Enrollment e ON s.regNo = e.regNo
WHERE e.Grade = 'A';
```
**Expected Output:**
```text
+--------+
| sName  |
+--------+
| Ali    |
| Sara   |
+--------+
```

#### **2. Display student name and course code of all those students who have 'F' grade in 5th semester.**
*Uses `INNER JOIN` with multiple conditions in the `WHERE` clause.*
```sql
SELECT s.sName, e.cCode 
FROM Student s
INNER JOIN Enrollment e ON s.regNo = e.regNo
WHERE e.Grade = 'F' AND e.semester = 5;
```
**Expected Output:**
```text
+--------+-------+
| sName  | cCode |
+--------+-------+
| Ahmed  | CS301 |
+--------+-------+
```

#### **3. Display data of all those students who have enrolled at least 10 courses.**
*Uses `INNER JOIN` combined with `GROUP BY` and `HAVING` to count enrollments per student.*
```sql
SELECT s.regNo, s.sName, s.sCity, s.sCGPA, s.sAge 
FROM Student s
INNER JOIN Enrollment e ON s.regNo = e.regNo
GROUP BY s.regNo, s.sName, s.sCity, s.sCGPA, s.sAge
HAVING COUNT(e.cCode) >= 10;
```
**Expected Output:**
```text
+-------+-------+-----------+--------+------+
| regNo | sName | sCity     | sCGPA  | sAge |
+-------+-------+-----------+--------+------+
| 101   | Ali   | Islamabad | 3.80   | 21   |
+-------+-------+-----------+--------+------+
```

#### **4. Display grade of 'Ali' in course 'CS101'.**
*Uses `INNER JOIN` to link Student and Enrollment, filtering by specific name and course code.*
```sql
SELECT e.Grade 
FROM Student s
INNER JOIN Enrollment e ON s.regNo = e.regNo
WHERE s.sName = 'Ali' AND e.cCode = 'CS101';
```
**Expected Output:**
```text
+-------+
| Grade |
+-------+
| A     |
+-------+
```

#### **5. Display all courses of 'Amir' along with grade, also display names of courses which are not yet enrolled by 'Amir'.**
*Uses `LEFT JOIN` to ensure ALL courses are displayed. It joins the Student table specifically for 'Amir' to fetch his grades. If he hasn't enrolled, the grade shows as `NULL`.*
```sql
SELECT c.cName, e.Grade 
FROM Course c
LEFT JOIN Student s ON s.sName = 'Amir'
LEFT JOIN Enrollment e ON c.cCode = e.cCode AND s.regNo = e.regNo;
```
**Expected Output:**
```text
+--------------------------+-------+
| cName                    | Grade |
+--------------------------+-------+
| Programming Fundamentals | A     |
| Data Structures          | B+    |
| Calculus                 | NULL  |  <-- Not enrolled by Amir
| Database Systems         | NULL  |  <-- Not enrolled by Amir
+--------------------------+-------+
```

#### **6. Display course names along with number of enrolled students in it. If no one has enrolled, display '0'.**
*Uses `LEFT JOIN` to keep all courses. Crucially, we use `COUNT(e.regNo)` instead of `COUNT(*)` because `COUNT(column)` ignores `NULL` values, correctly returning `0` for unenrolled courses.*
```sql
SELECT c.cName, COUNT(e.regNo) AS Enrolled_Students
FROM Course c
LEFT JOIN Enrollment e ON c.cCode = e.cCode
GROUP BY c.cCode, c.cName;
```
**Expected Output:**
```text
+--------------------------+-------------------+
| cName                    | Enrolled_Students |
+--------------------------+-------------------+
| Programming Fundamentals | 25                |
| Data Structures          | 18                |
| Advanced AI              | 0                 |  <-- No one enrolled
+--------------------------+-------------------+
```

#### **7. Display list of courses which are taught in 7th semester. (course name must not repeat)**
*Uses `INNER JOIN` and the `DISTINCT` keyword to remove duplicate course names.*
```sql
SELECT DISTINCT c.cName 
FROM Course c
INNER JOIN Enrollment e ON c.cCode = e.cCode
WHERE e.semester = 7;
```
**Expected Output:**
```text
+-------------------+
| cName             |
+-------------------+
| Final Year Project|
| Software Engineering|
+-------------------+
```

#### **8. Display list of all students by name and course name they have enrolled.**
*Uses two `INNER JOIN`s to connect Student ➔ Enrollment ➔ Course.*
```sql
SELECT s.sName, c.cName 
FROM Student s
INNER JOIN Enrollment e ON s.regNo = e.regNo
INNER JOIN Course c ON e.cCode = c.cCode;
```
**Expected Output:**
```text
+--------+--------------------------+
| sName  | cName                    |
+--------+--------------------------+
| Ali    | Programming Fundamentals |
| Ali    | Data Structures          |
| Sara   | Programming Fundamentals |
+--------+--------------------------+
```

#### **9. Display names of students and names of courses they have enrolled. Also display student's name that have not enrolled any course yet.**
*Uses `LEFT JOIN` starting from the Student table. This ensures all students are listed. If a student hasn't enrolled in anything, the course name will be `NULL`.*
```sql
SELECT s.sName, c.cName 
FROM Student s
LEFT JOIN Enrollment e ON s.regNo = e.regNo
LEFT JOIN Course c ON e.cCode = c.cCode;
```
**Expected Output:**
```text
+--------+--------------------------+
| sName  | cName                    |
+--------+--------------------------+
| Ali    | Programming Fundamentals |
| Sara   | Data Structures          |
| Hina   | NULL                     |  <-- Has not enrolled in any course
+--------+--------------------------+
```

#### **10. Display all those students who have not enrolled any course yet.**
*Uses `LEFT JOIN` and checks for `NULL` in the right table's primary key (`e.regNo`) to find students with no matching enrollment records.*
```sql
SELECT s.sName 
FROM Student s
LEFT JOIN Enrollment e ON s.regNo = e.regNo
WHERE e.regNo IS NULL;
```
**Expected Output:**
```text
+--------+
| sName  |
+--------+
| Hina   |
| Usman  |
+--------+
```