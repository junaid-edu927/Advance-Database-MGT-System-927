 -- Create Employee table
 CREATE TABLE Employee (
    Eid INT PRIMARY KEY,
    Ename VARCHAR(50),
    EAge INT CHECK (EAge BETWEEN 18 AND 60),
    ECity VARCHAR(50),
    E_Street VARCHAR(50),
    `E_House#` VARCHAR(20), 
    E_Basic_Salary DECIMAL(10,2),
    E_Bonus DECIMAL(10,2),
    E_Rank VARCHAR(20) CHECK (E_Rank IN ('Manager', 'Developer', 'Admin')),
    E_Department VARCHAR(20) DEFAULT 'CS' CHECK (E_Department IN ('HR', 'CS', 'IT', 'Labour'))
);

-- Create Project table
CREATE TABLE Project (
    p_id INT,
    pName VARCHAR(50),
    p_bonus DECIMAL(10,2),
    duration_in_months INT,
    Eid INT,
    PRIMARY KEY (p_id, Eid),
    FOREIGN KEY (Eid) REFERENCES Employee(Eid)
);


--Insert a record Employee
INSERT INTO Employee (Eid, Ename, EAge, ECity, E_Street, `E_House#`, E_Basic_Salary, E_Rank) 
VALUES (1, 'Ahmar', 25, 'isb', 'Street 44', '25', 85000.00, 'Developer');


--Insert Prerequisite Employees
INSERT INTO Employee (Eid, Ename, EAge, ECity, E_Street, `E_House#`, E_Basic_Salary, E_Bonus, E_Rank, E_Department) VALUES
(1, 'Ahmar', 25, 'isb', 'Street 1', '10', 85000, 5000, 'Developer', 'CS'),
(2, 'Danish', 30, 'rwp', 'Street 2', '20', 95000, 6000, 'Manager', 'IT'),
(3, 'Sara', 28, 'khi', 'Street 3', '30', 75000, 4000, 'Developer', 'CS'),
(4, 'Ali', 35, 'lhr', 'Street 4', '40', 120000, 10000, 'Admin', 'HR'),
(5, 'Zain', 22, 'isb', 'Street 5', '50', 65000, 3000, 'Developer', 'IT'),
(6, 'Hira', 29, 'rwp', 'Street 6', '60', 88000, 5500, 'Manager', 'CS'),
(7, 'Bilal', 40, 'khi', 'Street 7', '70', 150000, 15000, 'Admin', 'Labour'),
(8, 'Ayesha', 26, 'lhr', 'Street 8', '80', 70000, 4500, 'Developer', 'CS'),
(9, 'Usman', 32, 'isb', 'Street 9', '90', 105000, 8000, 'Manager', 'IT'),
(10, 'Fatima', 24, 'rwp', 'Street 10', '100', 60000, 2500, 'Developer', 'HR');


--Insert 50 Rows into the Project Table
INSERT INTO Project (p_id, pName, p_bonus, duration_in_months, Eid) VALUES
(1, 'E-Commerce Platform', 15000, 6, 1),
(2, 'Inventory Management', 12000, 4, 2),
(3, 'Customer Portal', 20000, 8, 3),
(4, 'Data Migration', 8000, 3, 4),
(5, 'Mobile App Revamp', 25000, 10, 5),
(6, 'Cloud Infrastructure', 30000, 12, 6),
(7, 'AI Chatbot', 18000, 5, 7),
(8, 'Payment Gateway', 22000, 7, 8),
(9, 'HR Automation', 10000, 4, 9),
(10, 'Security Audit', 14000, 2, 10),
(11, 'Website Redesign', 16000, 6, 1),
(12, 'API Integration', 9000, 3, 2),
(13, 'Reporting Dashboard', 11000, 5, 3),
(14, 'Email Marketing Tool', 7000, 2, 4),
(15, 'CRM Customization', 19000, 6, 5),
(16, 'Blockchain Ledger', 35000, 12, 6),
(17, 'IoT Sensor Network', 28000, 9, 7),
(18, 'Video Streaming App', 40000, 14, 8),
(19, 'Supply Chain Tracker', 21000, 8, 9),
(20, 'Machine Learning Model', 32000, 10, 10),
(21, 'Legacy System Upgrade', 13000, 5, 1),
(22, 'User Authentication', 8500, 3, 2),
(23, 'Search Engine Optimization', 6000, 2, 3),
(24, 'Social Media Dashboard', 17000, 6, 4),
(25, 'Automated Testing Suite', 14500, 4, 5),
(26, 'Disaster Recovery Plan', 26000, 7, 6),
(27, 'Virtual Reality Tour', 45000, 15, 7),
(28, 'Fintech Wallet', 38000, 11, 8),
(29, 'Fleet Management', 23000, 9, 9),
(30, 'Predictive Analytics', 29000, 8, 10),
(31, 'Document Management', 10500, 4, 1),
(32, 'Ticketing System', 12500, 5, 2),
(33, 'Knowledge Base', 9500, 3, 3),
(34, 'Event Management', 15500, 6, 4),
(35, 'E-Learning Platform', 27000, 10, 5),
(36, 'Healthcare Portal', 33000, 12, 6),
(37, 'Real Estate App', 24000, 8, 7),
(38, 'Restaurant POS', 18500, 7, 8),
(39, 'Logistics Tracker', 20500, 8, 9),
(40, 'Cybersecurity Tool', 31000, 10, 10),
(41, 'Chat Application', 16500, 6, 1),
(42, 'Forum Software', 11500, 4, 2),
(43, 'Booking Engine', 19500, 7, 3),
(44, 'Survey Tool', 7500, 2, 4),
(45, 'Inventory Scanner', 13500, 5, 5),
(46, 'Cloud Backup', 25500, 9, 6),
(47, 'Smart Home App', 36000, 11, 7),
(48, 'Crypto Exchange', 42000, 13, 8),
(49, 'Delivery App', 22500, 8, 9),
(50, 'Data Warehouse', 34000, 12, 10);