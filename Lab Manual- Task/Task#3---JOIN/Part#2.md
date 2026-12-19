
### Part 2: Cartesian Product Queries

#### **1. Display names of all those students who have "A" grades.**
```sql
SELECT s.sName 
FROM Student s, Enrollment e 
WHERE s.regNo = e.regNo AND e.Grade = 'A';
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

#### **2. Display student name and ccode of all those students who have 'F' grade in 5th semester.**
```sql
SELECT s.sName, e.cCode 
FROM Student s, Enrollment e 
WHERE s.regNo = e.regNo AND e.Grade = 'F' AND e.semester = 5;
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
```sql
SELECT s.regNo, s.sName, s.sCity, s.sCGPA, s.sAge 
FROM Student s, Enrollment e 
WHERE s.regNo = e.regNo 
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
```sql
SELECT e.Grade 
FROM Student s, Enrollment e 
WHERE s.regNo = e.regNo AND s.sName = 'Ali' AND e.cCode = 'CS101';
```
**Expected Output:**
```text
+-------+
| Grade |
+-------+
| A     |
+-------+
```

#### **5. Display all Grades of 'Irshad' in 7th semester.**
```sql
SELECT e.Grade 
FROM Student s, Enrollment e 
WHERE s.regNo = e.regNo AND s.sName = 'Irshad' AND e.semester = 7;
```
**Expected Output:**
```text
+-------+
| Grade |
+-------+
| B+    |
| A-    |
+-------+
```

#### **6. Display names of all courses and grades of 'Amir'.**
```sql
SELECT c.cName, e.Grade 
FROM Course c, Student s, Enrollment e 
WHERE c.cCode = e.cCode AND s.regNo = e.regNo AND s.sName = 'Amir';
```
**Expected Output:**
```text
+--------------------------+-------+
| cName                    | Grade |
+--------------------------+-------+
| Programming Fundamentals | A     |
| Data Structures          | B+    |
+--------------------------+-------+
```

#### **7. Display list of courses which are taught in 7th semester. (course name must not repeat)**
```sql
SELECT DISTINCT c.cName 
FROM Course c, Enrollment e 
WHERE c.cCode = e.cCode AND e.semester = 7;
```
**Expected Output:**
```text
+---------------------+
| cName               |
+---------------------+
| Final Year Project  |
| Software Engineering|
+---------------------+
```

#### **8. Display list of all students by name and course name they have enrolled.**
```sql
SELECT s.sName, c.cName 
FROM Student s, Enrollment e, Course c 
WHERE s.regNo = e.regNo AND e.cCode = c.cCode;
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

#### **9. Display total number of 'F' grade by 'Amir'.**
```sql
SELECT COUNT(e.Grade) AS Total_F_Grades 
FROM Student s, Enrollment e 
WHERE s.regNo = e.regNo AND s.sName = 'Amir' AND e.Grade = 'F';
```
**Expected Output:**
```text
+------------------+
| Total_F_Grades   |
+------------------+
| 2                |
+------------------+
```

#### **10. Display all those students who have not enrolled any course yet.**
```sql
SELECT sName 
FROM Student 
WHERE regNo NOT IN (
    SELECT regNo FROM Enrollment
);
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