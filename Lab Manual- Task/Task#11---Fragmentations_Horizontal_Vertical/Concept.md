## Topic: Distributed Database Design 
- Horizontal Fragmentation (PHF, DHF), 
- Vertical


```sql
CREATE DATABASE IF NOT EXISTS distribute_db_demo;
USE distribute_db_demo;
```

---

## 1. Primary Horizontal Fragmentation (PHF) — $\sigma$ + `UNION ALL`

### PHF Example 1: `orders` Fragmented by Region
```sql
--  creating table
CREATE TABLE orders_north (
    order_id INT NOT NULL PRIMARY KEY,
    customer_id INT NOT NULL,
    region VARCHAR(20) NOT NULL CHECK (region = 'North'),
    total_amount DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders_south (
    order_id INT NOT NULL PRIMARY KEY,
    customer_id INT NOT NULL,
    region VARCHAR(20) NOT NULL CHECK (region = 'South'),
    total_amount DECIMAL(10,2) NOT NULL
);

-- inserting value
INSERT INTO orders_north (order_id, customer_id, region, total_amount) VALUES
    (101, 1, 'North', 250.00),
    (102, 2, 'North', 410.50);

INSERT INTO orders_south (order_id, customer_id, region, total_amount) VALUES
    (201, 3, 'South', 180.00),
    (202, 4, 'South', 625.75);

-- before view
SELECT * FROM orders_north ORDER BY order_id;

--  fragment create
CREATE OR REPLACE VIEW vw_orders_all AS
    SELECT order_id, customer_id, region, total_amount FROM orders_north
    UNION ALL
    SELECT order_id, customer_id, region, total_amount FROM orders_south;

-- view fragment result
SELECT * FROM vw_orders_all ORDER BY order_id;
```

### PHF Example 2: `employees` Fragmented by Salary Band
```sql
--  creating table
CREATE TABLE employees_junior (
    emp_id INT NOT NULL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    salary DECIMAL(10,2) NOT NULL CHECK (salary < 50000)
);

CREATE TABLE employees_senior (
    emp_id INT NOT NULL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    salary DECIMAL(10,2) NOT NULL CHECK (salary >= 50000)
);

-- inserting value
INSERT INTO employees_junior (emp_id, full_name, salary) VALUES
    (1, 'Ali Raza', 38000.00),
    (2, 'Sana Tariq', 47500.00);

INSERT INTO employees_senior (emp_id, full_name, salary) VALUES
    (3, 'Bilal Ahmed', 62000.00),
    (4, 'Hina Mahmood', 85000.00);

-- before view
SELECT * FROM employees_senior ORDER BY emp_id;

--  fragment create
CREATE OR REPLACE VIEW vw_employees_all AS
    SELECT emp_id, full_name, salary FROM employees_junior
    UNION ALL
    SELECT emp_id, full_name, salary FROM employees_senior;

-- view fragment result 
SELECT * FROM vw_employees_all ORDER BY emp_id;
```

---

## 2. Derived Horizontal Fragmentation (DHF) — Parent-Driven $\sigma$ + `JOIN` + `UNION ALL`

### DHF Example 1: `order_items` Derived from `customers` (by Country)
```sql
-- Prerequisite PHF parent fragments: customers_pk, customers_uk
--  creating table
CREATE TABLE customers_pk (
    customer_id INT NOT NULL PRIMARY KEY,
    country CHAR(2) NOT NULL CHECK (country = 'PK')
);

CREATE TABLE customers_uk (
    customer_id INT NOT NULL PRIMARY KEY,
    country CHAR(2) NOT NULL CHECK (country = 'UK')
);

CREATE TABLE order_items_pk (
    order_item_id INT NOT NULL PRIMARY KEY,
    order_id INT NOT NULL,
    customer_id INT NOT NULL,
    sku VARCHAR(30) NOT NULL,
    qty INT NOT NULL
);

CREATE TABLE order_items_uk (
    order_item_id INT NOT NULL PRIMARY KEY,
    order_id INT NOT NULL,
    customer_id INT NOT NULL,
    sku VARCHAR(30) NOT NULL,
    qty INT NOT NULL
);

-- inserting value
INSERT INTO customers_pk (customer_id, country) VALUES
    (1, 'PK'),
    (2, 'PK');

INSERT INTO customers_uk (customer_id, country) VALUES
    (3, 'UK'),
    (4, 'UK');

INSERT INTO order_items_pk (order_item_id, order_id, customer_id, sku, qty) VALUES
    (1001, 101, 1, 'SKU-A1', 2),
    (1002, 102, 2, 'SKU-B2', 1);

INSERT INTO order_items_uk (order_item_id, order_id, customer_id, sku, qty) VALUES
    (2001, 201, 3, 'SKU-C3', 4),
    (2002, 202, 4, 'SKU-D4', 3);

-- before view
SELECT * FROM order_items_pk;

--  fragment create
CREATE OR REPLACE VIEW vw_order_items_all AS
    SELECT oi.order_item_id, oi.order_id, oi.customer_id, oi.sku, oi.qty
    FROM order_items_pk oi
    JOIN customers_pk c ON c.customer_id = oi.customer_id
    UNION ALL
    SELECT oi.order_item_id, oi.order_id, oi.customer_id, oi.sku, oi.qty
    FROM order_items_uk oi
    JOIN customers_uk c ON c.customer_id = oi.customer_id;

-- view fragment result 
SELECT * FROM vw_order_items_all ORDER BY order_item_id;
```

### DHF Example 2: `invoices` Derived from `accounts` (by Tier)
```sql
-- Prerequisite PHF parent fragments: accounts_ent, accounts_smb
--  creating table
CREATE TABLE accounts_ent (
    account_id INT NOT NULL PRIMARY KEY,
    tier VARCHAR(20) NOT NULL CHECK (tier = 'Enterprise')
);

CREATE TABLE accounts_smb (
    account_id INT NOT NULL PRIMARY KEY,
    tier VARCHAR(20) NOT NULL CHECK (tier = 'SMB')
);

CREATE TABLE invoices_ent (
    invoice_id INT NOT NULL PRIMARY KEY,
    account_id INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    status VARCHAR(20) NOT NULL
);

CREATE TABLE invoices_smb (
    invoice_id INT NOT NULL PRIMARY KEY,
    account_id INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    status VARCHAR(20) NOT NULL
);

-- inserting value
INSERT INTO accounts_ent (account_id, tier) VALUES
    (10, 'Enterprise'),
    (11, 'Enterprise');

INSERT INTO accounts_smb (account_id, tier) VALUES
    (20, 'SMB'),
    (21, 'SMB');

INSERT INTO invoices_ent (invoice_id, account_id, amount, status) VALUES
    (5001, 10, 15000.00, 'Paid'),
    (5002, 11, 22400.00, 'Pending');

INSERT INTO invoices_smb (invoice_id, account_id, amount, status) VALUES
    (6001, 20, 950.00, 'Paid'),
    (6002, 21, 1340.00, 'Overdue');

-- before view
SELECT * FROM invoices_ent ORDER BY invoice_id;

--  fragment create
CREATE OR REPLACE VIEW vw_invoices_all AS
    SELECT i.invoice_id, i.account_id, i.amount, i.status
    FROM invoices_ent i
    JOIN accounts_ent a ON a.account_id = i.account_id
    UNION ALL
    SELECT i.invoice_id, i.account_id, i.amount, i.status
    FROM invoices_smb i
    JOIN accounts_smb a ON a.account_id = i.account_id;

-- view fragment result 
SELECT * FROM vw_invoices_all ORDER BY invoice_id;
```

---

## 3. Vertical Fragmentation (VF) — $\pi$ (PK in Every Fragment) + `JOIN`[cite: 1]

### VF Example 1: `users` Split into Auth vs. Profile
```sql
--  creating table
CREATE TABLE users_auth (
    user_id INT NOT NULL PRIMARY KEY,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash CHAR(64) NOT NULL
);

CREATE TABLE users_profile (
    user_id INT NOT NULL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    bio VARCHAR(500) NULL,
    CONSTRAINT fk_users_profile_auth FOREIGN KEY (user_id) REFERENCES users_auth(user_id)
);

-- inserting value
INSERT INTO users_auth (user_id, email, password_hash) VALUES
    (1, 'ali@example.com', REPEAT('a', 64)),
    (2, 'sara@example.com', REPEAT('b', 64));

INSERT INTO users_profile (user_id, full_name, bio) VALUES
    (1, 'Ali Khan', 'Backend engineer'),
    (2, 'Sara Malik', NULL);

-- before view
SELECT * FROM users_profile;

--  fragment create
CREATE OR REPLACE VIEW vw_users_all AS
    SELECT a.user_id, a.email, a.password_hash, p.full_name, p.bio
    FROM users_auth a
    LEFT JOIN users_profile p ON p.user_id = a.user_id;

-- view fragment result
SELECT * FROM vw_users_all ORDER BY user_id;
```

### VF Example 2: `products` Split into Catalog vs. Ops
```sql
--  creating table
CREATE TABLE products_catalog (
    product_id INT NOT NULL PRIMARY KEY,
    product_name VARCHAR(120) NOT NULL,
    description TEXT NULL
);

CREATE TABLE products_ops (
    product_id INT NOT NULL PRIMARY KEY,
    unit_price DECIMAL(10,2) NOT NULL,
    stock_qty INT NOT NULL,
    CONSTRAINT fk_products_ops_catalog FOREIGN KEY (product_id) REFERENCES products_catalog(product_id)
);

-- inserting value
INSERT INTO products_catalog (product_id, product_name, description) VALUES
    (1, 'Mechanical Keyboard', 'Tactile switches, wireless'),
    (2, 'USB-C Hub', '7-in-1 aluminum dock');

INSERT INTO products_ops (product_id, unit_price, stock_qty) VALUES
    (1, 89.99, 45),
    (2, 49.50, 120);

-- before view
SELECT * FROM products_catalog;

--  fragment create
CREATE OR REPLACE VIEW vw_products_all AS
    SELECT c.product_id, c.product_name, c.description, o.unit_price, o.stock_qty
    FROM products_catalog c
    JOIN products_ops o ON o.product_id = c.product_id;

-- view fragment result 
SELECT * FROM vw_products_all ORDER BY product_id;
```

---

## 4. Hybrid Fragmentation — Reverse Reconstruction (`JOIN`, then `UNION ALL`)[cite: 1]

### Hybrid Example 1: `patients` (Split by Region, Then Auth vs. Clinical)
```sql
--  creating table
CREATE TABLE patients_east_auth (
    patient_id INT NOT NULL PRIMARY KEY,
    region VARCHAR(10) NOT NULL CHECK (region = 'East'),
    mrn VARCHAR(30) NOT NULL
);

CREATE TABLE patients_east_clinical (
    patient_id INT NOT NULL PRIMARY KEY,
    diagnosis VARCHAR(120) NOT NULL,
    CONSTRAINT fk_pat_east_clin FOREIGN KEY (patient_id) REFERENCES patients_east_auth(patient_id)
);

CREATE TABLE patients_west_auth (
    patient_id INT NOT NULL PRIMARY KEY,
    region VARCHAR(10) NOT NULL CHECK (region = 'West'),
    mrn VARCHAR(30) NOT NULL
);

CREATE TABLE patients_west_clinical (
    patient_id INT NOT NULL PRIMARY KEY,
    diagnosis VARCHAR(120) NOT NULL,
    CONSTRAINT fk_pat_west_clin FOREIGN KEY (patient_id) REFERENCES patients_west_auth(patient_id)
);

-- inserting value
INSERT INTO patients_east_auth (patient_id, region, mrn) VALUES
    (1, 'East', 'MRN-E01'),
    (2, 'East', 'MRN-E02');

INSERT INTO patients_east_clinical (patient_id, diagnosis) VALUES
    (1, 'Hypertension'),
    (2, 'Asthma');

INSERT INTO patients_west_auth (patient_id, region, mrn) VALUES
    (3, 'West', 'MRN-W01'),
    (4, 'West', 'MRN-W02');

INSERT INTO patients_west_clinical (patient_id, diagnosis) VALUES
    (3, 'Type 2 Diabetes'),
    (4, 'Migraine');

-- before view
SELECT * FROM patients_west_clinical ORDER BY patient_id;

--  fragment create
CREATE OR REPLACE VIEW vw_patients_hybrid AS
    SELECT a.patient_id, a.region, a.mrn, c.diagnosis
    FROM patients_east_auth a
    JOIN patients_east_clinical c ON c.patient_id = a.patient_id
    UNION ALL
    SELECT a.patient_id, a.region, a.mrn, c.diagnosis
    FROM patients_west_auth a
    JOIN patients_west_clinical c ON c.patient_id = a.patient_id;

-- view fragment result 
SELECT * FROM vw_patients_hybrid ORDER BY patient_id;
```

### Hybrid Example 2: `shipments` (Split by Hub, Then Routing vs. Billing)
```sql
--  creating table
CREATE TABLE shipments_lhr_route (
    shipment_id INT NOT NULL PRIMARY KEY,
    hub VARCHAR(10) NOT NULL CHECK (hub = 'LHR'),
    carrier VARCHAR(40) NOT NULL
);

CREATE TABLE shipments_lhr_bill (
    shipment_id INT NOT NULL PRIMARY KEY,
    cost DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_shp_lhr_bill FOREIGN KEY (shipment_id) REFERENCES shipments_lhr_route(shipment_id)
);

CREATE TABLE shipments_dxb_route (
    shipment_id INT NOT NULL PRIMARY KEY,
    hub VARCHAR(10) NOT NULL CHECK (hub = 'DXB'),
    carrier VARCHAR(40) NOT NULL
);

CREATE TABLE shipments_dxb_bill (
    shipment_id INT NOT NULL PRIMARY KEY,
    cost DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_shp_dxb_bill FOREIGN KEY (shipment_id) REFERENCES shipments_dxb_route(shipment_id)
);

-- inserting value
INSERT INTO shipments_lhr_route (shipment_id, hub, carrier) VALUES
    (1, 'LHR', 'DHL'),
    (2, 'LHR', 'FedEx');

INSERT INTO shipments_lhr_bill (shipment_id, cost) VALUES
    (1, 320.00),
    (2, 510.00);

INSERT INTO shipments_dxb_route (shipment_id, hub, carrier) VALUES
    (3, 'DXB', 'Emirates SkyCargo'),
    (4, 'DXB', 'UPS');

INSERT INTO shipments_dxb_bill (shipment_id, cost) VALUES
    (3, 740.00),
    (4, 295.00);

-- before view
SELECT * FROM shipments_dxb_route ORDER BY hub;

--  fragment create
CREATE OR REPLACE VIEW vw_shipments_hybrid AS
    SELECT r.shipment_id, r.hub, r.carrier, b.cost
    FROM shipments_lhr_route r
    JOIN shipments_lhr_bill b ON b.shipment_id = r.shipment_id
    UNION ALL
    SELECT r.shipment_id, r.hub, r.carrier, b.cost
    FROM shipments_dxb_route r
    JOIN shipments_dxb_bill b ON b.shipment_id = r.shipment_id;

-- view fragment result 
SELECT * FROM vw_shipments_hybrid ORDER BY shipment_id;
```