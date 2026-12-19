# SQL Joins 

## Setup — run once

- Creates database `join_lab`.
- Creates sample tables for:
  - Customers & orders
  - Students, courses & enrollments
  - Colors, sizes, employees & roles
- Includes unmatched rows so join behavior is easy to see.

```sql
CREATE DATABASE IF NOT EXISTS join_lab;
USE join_lab;

-- Dataset A: Customers & Orders
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    full_name   VARCHAR(50),
    city        VARCHAR(50)
);

CREATE TABLE orders (
    order_id    INT PRIMARY KEY,
    customer_id INT,
    amount      DECIMAL(10,2),
    order_date  DATE
);

INSERT INTO customers VALUES
(1, 'Amina Khan',  'Rawalpindi'),
(2, 'Bilal Ahmed', 'Islamabad'),
(3, 'Sara Malik',  'Lahore'),
(4, 'Omar Farooq', 'Karachi');

INSERT INTO orders VALUES
(101, 1, 2500.00, '2026-11-01'),
(102, 1, 1800.00, '2026-11-05'),
(103, 3, 4200.00, '2026-11-09'),
(104, 9, 1200.00, '2026-11-12'); -- orphan order

-- Dataset B: Students, Courses & Enrollments
CREATE TABLE students (
    student_id INT PRIMARY KEY,
    name       VARCHAR(50)
);

CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    title     VARCHAR(50)
);

CREATE TABLE enrollments (
    student_id INT,
    course_id  INT,
    grade      VARCHAR(2)
);

INSERT INTO students VALUES
(1, 'Zain'),
(2, 'Hina'),
(3, 'Tariq');

INSERT INTO courses VALUES
(10, 'SQL'),
(20, 'Python'),
(30, 'Networks');

INSERT INTO enrollments VALUES
(1, 10, 'A'),
(2, 20, 'B');

-- Dataset C: CROSS JOIN examples
CREATE TABLE colors (color_name VARCHAR(20));
CREATE TABLE sizes  (size_label VARCHAR(10));
CREATE TABLE employees (emp_id INT PRIMARY KEY, emp_name VARCHAR(50));
CREATE TABLE roles (role_id INT PRIMARY KEY, role_title VARCHAR(50));

INSERT INTO colors VALUES ('Red'), ('Blue'), ('Black');
INSERT INTO sizes  VALUES ('S'), ('M'), ('L');
INSERT INTO employees VALUES (1, 'Nadia'), (2, 'Usman');
INSERT INTO roles VALUES (1, 'QA'), (2, 'Support'), (3, 'Analyst');
```

---

# 1. INNER JOIN

- Returns **only matching rows** from both tables.
- Unmatched rows are excluded.
- Requires an `ON` condition.
- Plain `JOIN` means `INNER JOIN`.

### Example 1 — Customers with placed orders

- Shows customers who have at least one order.
- Customers without orders are not shown.
- Orphan orders are not shown.

```sql
SELECT
    c.customer_id,
    c.full_name,
    o.order_id,
    o.amount
FROM customers AS c
INNER JOIN orders AS o
    ON c.customer_id = o.customer_id;
```

### Example 2 — Students matched to enrolled courses

- 3-table inner join.
- Shows only students who are enrolled.
- Shows course title and grade.

```sql
SELECT
    s.name AS student_name,
    co.title AS course_title,
    e.grade
FROM enrollments AS e
JOIN students AS s
    ON e.student_id = s.student_id
JOIN courses AS co
    ON e.course_id = co.course_id;
```

---

# 2. LEFT JOIN

- Returns **all rows from the left table**.
- Matching rows from the right table are included.
- If no match exists, right-side columns are `NULL`.
- Also written as `LEFT OUTER JOIN`.

### Example 1 — All customers, including those with no orders

- Every customer appears.
- Customers without orders show `NULL` for order columns.

```sql
SELECT
    c.customer_id,
    c.full_name,
    o.order_id,
    o.amount
FROM customers AS c
LEFT OUTER JOIN orders AS o
    ON c.customer_id = o.customer_id;
```

### Example 2 — Students with no enrollments

- Anti-join pattern.
- Left join students to enrollments.
- Keep only rows where enrollment side is `NULL`.

```sql
SELECT
    s.student_id,
    s.name
FROM students AS s
LEFT JOIN enrollments AS e
    ON s.student_id = e.student_id
WHERE e.student_id IS NULL;
```

---

# 3. RIGHT JOIN

- Returns **all rows from the right table**.
- Matching rows from the left table are included.
- If no match exists, left-side columns are `NULL`.
- Also written as `RIGHT OUTER JOIN`.

### Example 1 — All orders, including orphan orders

- Every order appears.
- Orphan order has no customer, so customer columns are `NULL`.

```sql
SELECT
    o.order_id,
    o.customer_id AS order_customer_id,
    o.amount,
    c.full_name
FROM customers AS c
RIGHT OUTER JOIN orders AS o
    ON c.customer_id = o.customer_id;
```

### Example 2 — All courses, including courses with no enrollments

- Every course appears.
- Empty courses show `NULL` for student and grade.

```sql
SELECT
    co.course_id,
    co.title,
    e.student_id,
    e.grade
FROM enrollments AS e
RIGHT JOIN courses AS co
    ON e.course_id = co.course_id;
```

---

# 4. FULL OUTER JOIN

- Returns **all rows from both tables**.
- Missing matches appear as `NULL` on the missing side.
- MySQL does **not** support `FULL OUTER JOIN` directly.
- Emulate it with `LEFT JOIN` + `UNION` + `RIGHT JOIN`.

### Example 1 — Every customer and every order

- First query gets all customers plus matching orders.
- Second query gets all orders plus matching customers.
- `UNION` removes duplicate matched rows.

```sql
SELECT
    c.customer_id,
    c.full_name,
    o.order_id,
    o.amount
FROM customers AS c
LEFT JOIN orders AS o
    ON c.customer_id = o.customer_id

UNION

SELECT
    c.customer_id,
    c.full_name,
    o.order_id,
    o.amount
FROM customers AS c
RIGHT JOIN orders AS o
    ON c.customer_id = o.customer_id;
```

### Example 2 — Full reconciliation of students and enrollments

- Shows all students and all enrollment records.
- Unmatched students appear with `NULL` enrollment.
- Unmatched enrollments appear with `NULL` student name.

```sql
SELECT
    s.student_id,
    s.name,
    e.course_id,
    e.grade
FROM students AS s
LEFT JOIN enrollments AS e
    ON s.student_id = e.student_id

UNION

SELECT
    e.student_id,
    s.name,
    e.course_id,
    e.grade
FROM students AS s
RIGHT JOIN enrollments AS e
    ON s.student_id = e.student_id;
```

---

# 5. CROSS JOIN

- Produces a **Cartesian product**.
- Every row of table A is paired with every row of table B.
- Does **not** need an `ON` condition.
- Row count = `rows in A × rows in B`.
- Be careful with large tables.

### Example 1 — Color and size combinations

- 3 colors × 3 sizes = 9 rows.
- Creates a product variant preview.

```sql
SELECT
    c.color_name,
    s.size_label,
    CONCAT(c.color_name, ' - ', s.size_label) AS sku_preview
FROM colors AS c
CROSS JOIN sizes AS s
ORDER BY c.color_name, s.size_label;
```

### Example 2 — Employee and role coverage matrix

- 2 employees × 3 roles = 6 rows.
- Useful for shift/rotation planning.

```sql
SELECT
    e.emp_name,
    r.role_title
FROM employees AS e
CROSS JOIN roles AS r
ORDER BY e.emp_id, r.role_id;
```

---

## Quick Comparison

| Join Type | Keeps Unmatched Left? | Keeps Unmatched Right? | Needs `ON`? | MySQL Workbench Note |
| :--- | :---: | :---: | :---: | :--- |
| `INNER JOIN` | No | No | Yes | Default `JOIN` |
| `LEFT JOIN` | Yes | No | Yes | Also `LEFT OUTER JOIN` |
| `RIGHT JOIN` | No | Yes | Yes | Also `RIGHT OUTER JOIN` |
| `FULL OUTER JOIN` | Yes | Yes | Yes | Emulate with `LEFT` + `UNION` + `RIGHT` |
| `CROSS JOIN` | N/A | N/A | No | Watch for large row multiplication |

---

## Easy Memory Rules

- `INNER JOIN` → only matches.
- `LEFT JOIN` → keep all left rows.
- `RIGHT JOIN` → keep all right rows.
- `FULL OUTER JOIN` → keep both sides; MySQL needs `UNION` emulation.
- `CROSS JOIN` → every row with every row.
- Use `LEFT JOIN ... WHERE right_key IS NULL` to find missing matches.
- Use `UNION` instead of `UNION ALL` when you want duplicate matched rows removed.