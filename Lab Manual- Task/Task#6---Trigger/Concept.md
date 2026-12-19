# Triggers in SQL

## What is a trigger?
- A **trigger** is a stored database object.
- It runs **automatically** when `INSERT`, `UPDATE`, or `DELETE` happens.
- It can be attached to a **table** or **view**.
- Triggers are useful for:
  - Audit logging
  - Maintaining summary/budget tables
  - Enforcing business rules
  - Redirecting view changes to base tables
  - Soft deletes / protecting rows

> **DBMS note:**  
> - The `AFTER` examples below use **MySQL** syntax (`DELIMITER`, `NEW`, `OLD`).  
> - The `INSTEAD OF` examples use **SQL Server / T-SQL** syntax (`inserted`, `deleted`, `SET NOCOUNT ON`, `RAISERROR`).  
> - Do not mix these syntaxes in the same database.

---

## Setup

- Create demo database.
- Create `employees`, `audit_log`, and `dept_budget` tables.
- Insert initial budget rows.
- Create a view for employee summary.

```sql
CREATE DATABASE IF NOT EXISTS trigger_demo;
USE trigger_demo;

CREATE TABLE employees (
    emp_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL,
    salary DECIMAL(10,2) NOT NULL
);

CREATE TABLE audit_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    emp_id INT,
    action_type VARCHAR(20),
    details VARCHAR(255),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE dept_budget (
    department VARCHAR(50) PRIMARY KEY,
    total_salary DECIMAL(12,2) NOT NULL DEFAULT 0
);

INSERT INTO dept_budget (department, total_salary) VALUES
('IT', 0),
('HR', 0);

CREATE VIEW v_employee_summary AS
SELECT emp_id, full_name, department, salary
FROM employees;
```

---

# 1. AFTER Triggers

- Run **after** the table change happens.
- Commonly used in MySQL for audit and summary maintenance.

---

## AFTER INSERT

### Example 1A — Audit new employee insert

- When a new employee is inserted, write an audit log row.
- Uses `NEW.emp_id`, `NEW.full_name`, `NEW.department`, `NEW.salary`.

```sql
DELIMITER //
CREATE TRIGGER trg_after_emp_insert_audit
AFTER INSERT ON employees
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (emp_id, action_type, details)
    VALUES (
        NEW.emp_id,
        'INSERT',
        CONCAT('Added ', NEW.full_name, ' to ', NEW.department, ' with salary ', NEW.salary)
    );
END //
DELIMITER ;

-- Test
INSERT INTO employees (full_name, department, salary)
VALUES ('Ayesha Khan', 'IT', 85000.00);

SELECT * FROM audit_log;
```

### Example 1B — Update department salary total after insert

- When an employee is inserted, add salary to `dept_budget`.
- If department row does not exist, create it using `ON DUPLICATE KEY UPDATE`.

```sql
DELIMITER //
CREATE TRIGGER trg_after_emp_insert_budget
AFTER INSERT ON employees
FOR EACH ROW
BEGIN
    INSERT INTO dept_budget (department, total_salary)
    VALUES (NEW.department, NEW.salary)
    ON DUPLICATE KEY UPDATE
        total_salary = total_salary + NEW.salary;
END //
DELIMITER ;

-- Test
INSERT INTO employees (full_name, department, salary)
VALUES ('Bilal Ahmed', 'HR', 60000.00);

SELECT * FROM dept_budget;
```

---

## AFTER UPDATE

### Example 2A — Log salary and department changes

- When an employee is updated, log old and new salary/department.
- Uses both `OLD` and `NEW`.

```sql
DELIMITER //
CREATE TRIGGER trg_after_emp_update_audit
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (emp_id, action_type, details)
    VALUES (
        NEW.emp_id,
        'UPDATE',
        CONCAT(
            'Salary: ', OLD.salary, ' -> ', NEW.salary,
            '; Dept: ', OLD.department, ' -> ', NEW.department
        )
    );
END //
DELIMITER ;

-- Test
UPDATE employees
SET salary = 95000.00
WHERE full_name = 'Ayesha Khan';

SELECT * FROM audit_log;
```

### Example 2B — Recalculate department salary totals after update

- If department stays same: adjust budget by salary difference.
- If department changes: subtract old salary from old department, add new salary to new department.

```sql
DELIMITER //
CREATE TRIGGER trg_after_emp_update_budget
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    IF OLD.department = NEW.department THEN
        UPDATE dept_budget
        SET total_salary = total_salary - OLD.salary + NEW.salary
        WHERE department = NEW.department;
    ELSE
        UPDATE dept_budget
        SET total_salary = total_salary - OLD.salary
        WHERE department = OLD.department;

        INSERT INTO dept_budget (department, total_salary)
        VALUES (NEW.department, NEW.salary)
        ON DUPLICATE KEY UPDATE
            total_salary = total_salary + NEW.salary;
    END IF;
END //
DELIMITER ;

-- Test
UPDATE employees
SET department = 'HR', salary = 90000.00
WHERE full_name = 'Ayesha Khan';

SELECT * FROM dept_budget;
```

---

## AFTER DELETE

### Example 3A — Record deleted employee in audit log

- When an employee is deleted, log the removed row.
- Uses `OLD` values because the row no longer exists as `NEW`.

```sql
DELIMITER //
CREATE TRIGGER trg_after_emp_delete_audit
AFTER DELETE ON employees
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (emp_id, action_type, details)
    VALUES (
        OLD.emp_id,
        'DELETE',
        CONCAT('Removed ', OLD.full_name, ' from ', OLD.department, ' (last salary: ', OLD.salary, ')')
    );
END //
DELIMITER ;

-- Test
DELETE FROM employees WHERE full_name = 'Bilal Ahmed';

SELECT * FROM audit_log;
```

### Example 3B — Subtract deleted employee salary from budget

- When an employee is deleted, reduce department total.
- `GREATEST(..., 0)` prevents negative totals.

```sql
DELIMITER //
CREATE TRIGGER trg_after_emp_delete_budget
AFTER DELETE ON employees
FOR EACH ROW
BEGIN
    UPDATE dept_budget
    SET total_salary = GREATEST(total_salary - OLD.salary, 0)
    WHERE department = OLD.department;
END //
DELIMITER ;

-- Test
DELETE FROM employees WHERE full_name = 'Ayesha Khan';

SELECT * FROM dept_budget;
```

---

# 2. INSTEAD OF Triggers

- Run **instead of** the original `INSERT`, `UPDATE`, or `DELETE`.
- Common in **SQL Server** for views.
- Useful when a view cannot be updated directly.

> These examples use SQL Server / T-SQL syntax.

---

## INSTEAD OF INSERT

### Example 4A — Insert through a view and write audit log

- Intercepts insert on `v_employee_summary`.
- Inserts into base table `employees`.
- Also logs the insert action.

```sql
CREATE TRIGGER trg_instead_insert_view_audit
ON v_employee_summary
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO employees (full_name, department, salary)
    SELECT full_name, department, salary
    FROM inserted;

    INSERT INTO audit_log (emp_id, action_type, details)
    SELECT e.emp_id, 'INSTEAD_OF_INSERT', CONCAT('Inserted via view: ', i.full_name)
    FROM inserted i
    JOIN employees e
      ON e.full_name = i.full_name AND e.department = i.department;
END;

-- Test
INSERT INTO v_employee_summary (full_name, department, salary)
VALUES ('Sara Malik', 'IT', 78000.00);
```

### Example 4B — Enforce minimum salary through view

- Intercepts insert on the view.
- If salary is below `40000`, store `40000` instead.

```sql
CREATE TRIGGER trg_instead_insert_view_min_salary
ON v_employee_summary
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO employees (full_name, department, salary)
    SELECT
        full_name,
        department,
        CASE WHEN salary < 40000 THEN 40000 ELSE salary END
    FROM inserted;
END;

-- Test
INSERT INTO v_employee_summary (full_name, department, salary)
VALUES ('Zain Raza', 'HR', 25000.00);
```

---

## INSTEAD OF UPDATE

### Example 5A — Route view update to base table and log change

- Intercepts update on the view.
- Updates `employees` using `inserted`.
- Logs the new salary.

```sql
CREATE TRIGGER trg_instead_update_view_sync
ON v_employee_summary
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE e
    SET
        e.full_name = i.full_name,
        e.department = i.department,
        e.salary = i.salary
    FROM employees e
    INNER JOIN inserted i ON e.emp_id = i.emp_id;

    INSERT INTO audit_log (emp_id, action_type, details)
    SELECT i.emp_id, 'INSTEAD_OF_UPDATE', CONCAT('Updated salary to ', i.salary)
    FROM inserted i;
END;

-- Test
UPDATE v_employee_summary
SET salary = 88000.00
WHERE emp_id = 1;
```

### Example 5B — Block salary decreases through view

- Intercepts update on the view.
- If new salary is lower than old salary, raise error and rollback.
- Otherwise update department and salary.

```sql
CREATE TRIGGER trg_instead_update_view_guard
ON v_employee_summary
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN deleted d ON i.emp_id = d.emp_id
        WHERE i.salary < d.salary
    )
    BEGIN
        RAISERROR ('Salary reductions through v_employee_summary are not allowed.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END;

    UPDATE e
    SET e.department = i.department, e.salary = i.salary
    FROM employees e
    INNER JOIN inserted i ON e.emp_id = i.emp_id;
END;

-- Test
UPDATE v_employee_summary
SET salary = 50000.00
WHERE emp_id = 1;
```

---

## INSTEAD OF DELETE

### Example 6A — Soft delete instead of permanent delete

- Add `is_active` column.
- Intercepts delete on the view.
- Marks employee inactive instead of deleting.
- Logs soft delete.

```sql
ALTER TABLE employees ADD is_active BIT NOT NULL DEFAULT 1;

CREATE TRIGGER trg_instead_delete_view_soft
ON v_employee_summary
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE e
    SET e.is_active = 0
    FROM employees e
    INNER JOIN deleted d ON e.emp_id = d.emp_id;

    INSERT INTO audit_log (emp_id, action_type, details)
    SELECT emp_id, 'SOFT_DELETE', 'Marked inactive instead of deleting'
    FROM deleted;
END;

-- Test
DELETE FROM v_employee_summary WHERE emp_id = 1;
```

### Example 6B — Log delete attempt and protect Executive department

- Intercepts delete on the view.
- Always logs the delete attempt.
- Deletes only employees who are not in `Executive`.

```sql
CREATE TRIGGER trg_instead_delete_view_protect
ON v_employee_summary
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO audit_log (emp_id, action_type, details)
    SELECT emp_id, 'DELETE_BLOCKED', 'Attempted delete via view'
    FROM deleted;

    DELETE e
    FROM employees e
    INNER JOIN deleted d ON e.emp_id = d.emp_id
    WHERE e.department <> 'Executive';
END;

-- Test
DELETE FROM v_employee_summary WHERE emp_id = 2;
```

---

## Quick Summary

- `AFTER INSERT` → log new rows or update totals.
- `AFTER UPDATE` → log old/new values or adjust totals.
- `AFTER DELETE` → log removed rows or subtract totals.
- `INSTEAD OF INSERT` → redirect view insert to base table.
- `INSTEAD OF UPDATE` → redirect view update and enforce rules.
- `INSTEAD OF DELETE` → soft delete or protect rows.
- Use `NEW` / `OLD` in MySQL triggers.
- Use `inserted` / `deleted` in SQL Server triggers.
