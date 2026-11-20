
# Banking System Transaction Management

## Scenario
Assume you have a banking system, and you want to transfer money between accounts. You need to ensure that:
- The process happens within a transaction.
- A partial rollback occurs if part of the transaction fails.
- The transaction is committed if everything is successful.

---

## Step 0: Create and Use Database 
Before creating tables, we need to create a dedicated database for this scenario and switch to it.

```sql
-- Create the database
CREATE DATABASE BankingSystem;

-- Use the newly created database
USE BankingSystem;
```

---

## Step 1: Create a Sample Table
Create the `accounts` table to store customer IDs, names, and their current balances.

```sql
CREATE TABLE accounts (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    balance DECIMAL(10, 2)
);
```

---

## Step 2: Insert Initial Data
Insert sample records for Alice, Bob, and Charlie to simulate a real banking environment.

```sql
INSERT INTO accounts (id, name, balance) VALUES (1, 'Alice', 1000.00); 
INSERT INTO accounts (id, name, balance) VALUES (2, 'Bob', 1500.00); 
INSERT INTO accounts (id, name, balance) VALUES (3, 'Charlie', 2000.00);
```

---

## Step 3: Perform a Transaction with SAVEPOINT

```sql
-- 1. Start the transaction
START TRANSACTION;

-- 2. Deduct 300 from Alice's account
UPDATE accounts SET balance = balance - 300 WHERE name = 'Alice';

-- 3. Create a savepoint before transferring to Bob
SAVEPOINT TransferToBob;

-- 4. Transfer 300 to Bob's account
UPDATE accounts SET balance = balance + 300 WHERE name = 'Bob';

-- 5 & 6. Simulate an issue and perform a partial rollback
-- (In MySQL Workbench, we manually execute the rollback to the savepoint to simulate the error handling)
ROLLBACK TO SAVEPOINT TransferToBob;

-- 7. Fix the error (e.g., transfer a valid amount to Charlie instead of the failed operation)
UPDATE accounts SET balance = balance + 100 WHERE name = 'Charlie';

-- 8. Commit the transaction after the fix
COMMIT;
```

---

## Explanation

1. **Start Transaction**: The transaction starts with `START TRANSACTION` (MySQL equivalent of `BEGIN TRANSACTION`). This ensures all subsequent operations are treated as a single unit of work.
2. **Deduct from Alice**: We deduct `300` from Alice's account. This change is currently temporary and uncommitted.
3. **Create Savepoint**: A `SAVEPOINT` named `TransferToBob` is created. This acts as a bookmark. If a subsequent operation fails, we can roll back to this exact point without undoing Alice's deduction.
4. **Transfer to Bob**: The transfer of `300` to Bob is performed. 
5. **Simulate Issue & Rollback**: We simulate an error (like an invalid data insertion). To handle this, we use `ROLLBACK TO SAVEPOINT TransferToBob`. This undoes *only* Bob's transfer, but keeps Alice's deduction intact.
6. **Fix the Error**: The error is corrected, and the balance for Charlie is updated with a valid amount (`100`).
7. **Commit**: Finally, `COMMIT` is executed. This makes all the successful changes (Alice's deduction and Charlie's addition) permanent in the database.
```