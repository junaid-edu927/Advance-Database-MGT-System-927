-- Display whole address of employee along with name.
SELECT Ename AS "Emp Name", 
       CONCAT(`E_House#`, ', ', E_Street, ', ', ECity) AS "Address" 
FROM Employee;

-- Display 30% top records of Employees.
SELECT TOP 30 PERCENT * FROM Employee;
--SELECT * FROM Employee LIMIT 30; 

--Display names of employees whose address is “house number 44, street no 25, Rwp”.
SELECT Ename FROM Employee 
WHERE `E_House#` = '44' AND E_Street = 'street no 25' AND ECity = 'Rwp';

--Display data of employees who live in “isb or rwp or khi or lhr”. (Do not use OR)
SELECT * FROM Employee 
WHERE ECity IN ('isb', 'rwp', 'khi', 'lhr');

--Display employees whose age is more than 18 and less than 33. (Do not use > or <)
SELECT * FROM Employee 
WHERE EAge BETWEEN 19 AND 32;

--Display employees whose name starts with “S” and does not contain “I” in it.
SELECT * FROM Employee 
WHERE Ename LIKE 'S%' AND Ename NOT LIKE '%I%' AND Ename NOT LIKE '%i%';

--Display all cities of employee. (city name must not repeat)
SELECT DISTINCT ECity FROM Employee;

--Display All employees of “isb” from younger to older.
SELECT * FROM Employee 
WHERE ECity = 'isb' 
ORDER BY EAge ASC;

--Display name of employee and total salary (basic + bonus).
SELECT Ename, (E_Basic_Salary + COALESCE(E_Bonus, 0)) AS Total_Salary 
FROM Employee;

--Display total number of employees.
SELECT COUNT(*) AS Total_Employees FROM Employee;

--Display total number of employees working in each department.
SELECT E_Department, COUNT(*) AS Total_Employees 
FROM Employee 
GROUP BY E_Department;

--Display Total expenditures of company. (Emp Salary + Emp Bonus + All Project Bonus)
SELECT 
    (SELECT SUM(E_Basic_Salary + COALESCE(E_Bonus, 0)) FROM Employee) + 
    (SELECT SUM(p_bonus) FROM Project) AS Total_Expenditures;

--Display names of projects in which ‘Ahmar’ is working.
SELECT P.pName 
FROM Project P 
JOIN Employee E ON P.Eid = E.Eid 
WHERE E.Ename = 'Ahmar';

--Display total project bonus of ‘Danish’.
SELECT SUM(P.p_bonus) AS Total_Project_Bonus 
FROM Project P 
JOIN Employee E ON P.Eid = E.Eid 
WHERE E.Ename = 'Danish';

--Display total expenditures of departments with > 1 Million. (Expenditure = sum of basic salary only)
SELECT E_Department, SUM(E_Basic_Salary) AS Total_Expenditure 
FROM Employee 
GROUP BY E_Department 
HAVING SUM(E_Basic_Salary) > 1000000;

