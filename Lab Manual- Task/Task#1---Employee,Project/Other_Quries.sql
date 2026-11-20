--Change basic salary of all employees, add increment of 5% to all.
UPDATE Employee 
SET E_Basic_Salary = E_Basic_Salary * 1.05;

--Delete only those employees whose salary is above 1 Million.
DELETE FROM Employee 
WHERE E_Basic_Salary > 1000000;

--Change data type employee bonus to “float”.
ALTER TABLE Employee MODIFY COLUMN E_Bonus FLOAT;
---ALTER TABLE Employee ALTER COLUMN E_Bonus FLOAT;

--Add a primary key in employee table (assuming it was forgotten).
ALTER TABLE Employee 
ADD PRIMARY KEY (Eid);


--Drop primary key constraint created in the above query.
ALTER TABLE Employee DROP PRIMARY KEY;
---ALTER TABLE Employee DROP CONSTRAINT PK_Employee; 

--Add a new column ‘e_father_name’ in employee table.
ALTER TABLE Employee 
ADD e_father_name VARCHAR(50);


--Drop E_age column from employee table.
ALTER TABLE Employee 
DROP COLUMN EAge;