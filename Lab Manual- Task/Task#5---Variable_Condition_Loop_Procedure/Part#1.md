
### Prerequisite: Setup Sample `Employee` Table
Run this first so the queries have data to work with.
```sql
CREATE DATABASE IF NOT EXISTS CompanyDB;
USE CompanyDB;

CREATE TABLE IF NOT EXISTS Employee (
    Emp_id INT PRIMARY KEY,
    name VARCHAR(50),
    age INT
);

INSERT INTO Employee (Emp_id, name, age) VALUES 
(1, 'Alice', 30), 
(2, 'Bob', 45), 
(3, 'Charlie', 25), 
(4, 'David', 50);
```

---

### Query 1: Declare Variables and Display in a Single Line
In MySQL, we use session variables (`@variable_name`) for simple script-level variable storage, and `CONCAT()` with `SELECT` to "print" the output.

```sql
-- 1. Declare and store values in session variables
SET @v_name = 'Ali Khan';
SET @v_address = 'House 12, Street 4, Islamabad';

-- 2. Display name and address in a single line using SELECT (MySQL's equivalent of PRINT)
SELECT CONCAT(@v_name, ' | ', @v_address) AS Name_and_Address;
```
**Expected Output:**
```text
+---------------------------------------+
| Name_and_Address                      |
+---------------------------------------+
| Ali Khan | House 12, Street 4, Islamabad |
+---------------------------------------+
```

---

### Query 2: Display Table of 10 using a Loop
MySQL requires a Stored Procedure to use the `DECLARE` and `WHILE` loop syntax. We will insert the results into a temporary table to display them cleanly.

```sql
-- Drop procedure if it already exists
DROP PROCEDURE IF EXISTS PrintTableOf10;

DELIMITER //

CREATE PROCEDURE PrintTableOf10()
BEGIN
    -- Declare variables for the loop
    DECLARE counter INT DEFAULT 1;
    DECLARE output_text VARCHAR(50);
    
    -- Create a temporary table to hold the output
    DROP TEMPORARY TABLE IF EXISTS TempOutput;
    CREATE TEMPORARY TABLE TempOutput (Result VARCHAR(50));
    
    -- Loop from 1 to 10
    WHILE counter <= 10 DO
        SET output_text = CONCAT('10 x ', counter, ' = ', 10 * counter);
        INSERT INTO TempOutput (Result) VALUES (output_text);
        SET counter = counter + 1;
    END WHILE;
    
    -- Display the results
    SELECT Result AS Table_of_10 FROM TempOutput;
    
    -- Clean up
    DROP TEMPORARY TABLE TempOutput;
END //

DELIMITER ;

-- Execute the procedure
CALL PrintTableOf10();
```
**Expected Output:**
```text
+-------------+
| Table_of_10 |
+-------------+
| 10 x 1 = 10 |
| 10 x 2 = 20 |
| 10 x 3 = 30 |
| 10 x 4 = 40 |
| 10 x 5 = 50 |
| 10 x 6 = 60 |
| 10 x 7 = 70 |
| 10 x 8 = 80 |
| 10 x 9 = 90 |
| 10 x 10 = 100|
+-------------+
```

---

### Query 3: Youngest Employee's Name and Age
*Interpretation: Display the name of the youngest employee 5 times, and then display his age.*

```sql
DROP PROCEDURE IF EXISTS DisplayYoungestEmployee;

DELIMITER //

CREATE PROCEDURE DisplayYoungestEmployee()
BEGIN
    -- Declare variables to hold employee data
    DECLARE youngest_age INT;
    DECLARE youngest_name VARCHAR(50);
    DECLARE loop_counter INT DEFAULT 1;
    
    -- Find the age and name of the youngest employee
    SELECT age, name INTO youngest_age, youngest_name 
    FROM Employee 
    ORDER BY age ASC 
    LIMIT 1;
    
    -- Create temporary table for output
    DROP TEMPORARY TABLE IF EXISTS TempOutput;
    CREATE TEMPORARY TABLE TempOutput (Output_Line VARCHAR(100));
    
    -- Loop to display the name 5 times
    WHILE loop_counter <= 5 DO
        INSERT INTO TempOutput (Output_Line) VALUES (youngest_name);
        SET loop_counter = loop_counter + 1;
    END WHILE;
    
    -- Display his age
    INSERT INTO TempOutput (Output_Line) VALUES (CONCAT('Age: ', youngest_age));
    
    -- Show results
    SELECT Output_Line FROM TempOutput;
    DROP TEMPORARY TABLE TempOutput;
END //

DELIMITER ;

-- Execute the procedure
CALL DisplayYoungestEmployee();
```
**Expected Output:**
```text
+-------------+
| Output_Line |
+-------------+
| Charlie     |
| Charlie     |
| Charlie     |
| Charlie     |
| Charlie     |
| Age: 25     |
+-------------+
```
*(Note: If your assignment meant "print the name 'age' times", simply change the `WHILE loop_counter <= 5` condition to `WHILE loop_counter <= youngest_age`)*.

---

### Query 4: Eldest Employee without using `MAX()`
The prompt gives a specific hint: *"Emp_id are assigned from 1 to onward... first employee's eid is 1, second is 2"*. This means the eldest employee (the last one added/highest ID) will simply have an `Emp_id` equal to the total number of employees. We can find this using `COUNT()`.

```sql
-- Since Emp_id is sequential (1, 2, 3... N), the eldest employee has the highest Emp_id.
-- The highest Emp_id is exactly equal to the total count of rows in the table.
-- We use COUNT() once to find the total number of employees, which equals the eldest's Emp_id.

SELECT name AS Eldest_Employee_Name 
FROM Employee 
WHERE Emp_id = (SELECT COUNT(*) FROM Employee);
```
**Expected Output:**
```text
+------------------------+
| Eldest_Employee_Name   |
+------------------------+
| David                  |
+------------------------+
```
*(Explanation: David has `Emp_id = 4`. The `COUNT(*)` of the Employee table is 4. Therefore, `WHERE 4 = 4` returns David, successfully finding the "max" without using the `MAX()` function).*

---
---
## Alternative 

---

### **Query 1: Declare Variables and Print in a Single Line**
**Task:** Declare two variables for name and address, store values, and display them in a single line using a `PRINT` statement.

```sql
-- Step 1: Declare variables for name and address
DECLARE @myName VARCHAR(50);
DECLARE @myAddress VARCHAR(100);

-- Step 2: Store your name and address in the respective variables
SET @myName = 'Ali Khan';
SET @myAddress = 'House 12, Street 4, Islamabad';

-- Step 3: Display name and address in a single line using the PRINT statement
-- We use the '+' operator to concatenate the strings and variables
PRINT 'Name: ' + @myName + ', Address: ' + @myAddress;
```

**Expected Output:**
```text
Name: Ali Khan, Address: House 12, Street 4, Islamabad
```

---

### **Query 2: Display Table of 10 Using a Loop**
**Task:** Display the table of 10 in the specified format using a loop.

```sql
-- Step 1: Declare a counter variable and initialize it to 1
DECLARE @counter INT = 1;

-- Step 2: Start a WHILE loop that runs as long as the counter is <= 10
WHILE @counter <= 10
BEGIN
    -- Step 3: Print the formatted string
    -- CAST is used to convert the integer values into VARCHAR so they can be concatenated with '+'
    PRINT '10 x ' + CAST(@counter AS VARCHAR(2)) + ' = ' + CAST((10 * @counter) AS VARCHAR(3));
    
    -- Step 4: Increment the counter by 1 to avoid an infinite loop
    SET @counter = @counter + 1;
END
```

**Expected Output:**
```text
10 x 1 = 10
10 x 2 = 20
10 x 3 = 30
10 x 4 = 40
10 x 5 = 50
10 x 6 = 60
10 x 7 = 70
10 x 8 = 80
10 x 9 = 90
10 x 10 = 100
```

---

### **Query 3: Display Youngest Employee's Name (5 × Age) Times**
**Task:** Store the age of the youngest employee in a variable and display their name `5 * age` times. 
*(Assumption: The `Employee` table has columns `Emp_Name` and `Age`)*.

```sql
-- Step 1: Declare variables to hold the youngest age, name, and loop counters
DECLARE @youngestAge INT;
DECLARE @youngestName VARCHAR(50);
DECLARE @loopCounter INT = 1;
DECLARE @maxLimit INT;

-- Step 2: Find and store the age of the youngest employee using the MIN() function
SELECT @youngestAge = MIN(Age) FROM Employee;

-- Step 3: Find and store the name of that youngest employee
SELECT TOP 1 @youngestName = Emp_Name FROM Employee WHERE Age = @youngestAge;

-- Step 4: Calculate the total number of times to print (5 times his age)
SET @maxLimit = 5 * @youngestAge;

-- Step 5: Use a loop to display the name the calculated number of times
WHILE @loopCounter <= @maxLimit
BEGIN
    PRINT @youngestName;
    
    -- Increment the loop counter
    SET @loopCounter = @loopCounter + 1;
END
```

**Expected Output:** 
*(Assuming the youngest employee is "Sara" and her age is 20. The loop will run 5 * 20 = 100 times)*
```text
Sara
Sara
Sara
... (repeated 100 times in total) ...
Sara
```

---

### **Query 4: Find Eldest Employee Without Using MAX()**
**Task:** Display the name of the eldest employee without using the `MAX()` aggregate function. You are allowed to use the `COUNT()` function once.
*(Assumption: The `Employee` table has columns `Emp_Name` and `Age`)*.

**Logic:** We can find the eldest employee by checking how many people are *older* than them. For the eldest person, the count of people with a strictly greater age will be exactly `0`.

```sql
-- Step 1: Select the employee name from the main table (aliased as E1)
SELECT E1.Emp_Name AS Eldest_Employee_Name
FROM Employee E1
WHERE (
    -- Step 2: Use a subquery with COUNT() to count how many employees (E2) 
    -- have an age strictly greater than the current employee (E1)
    SELECT COUNT(*) 
    FROM Employee E2 
    WHERE E2.Age > E1.Age
) = 0; 
-- Step 3: If the count of older people is 0, it means E1 is the eldest employee.
```

**Expected Output:**
```text
Eldest_Employee_Name
--------------------
John Smith
```