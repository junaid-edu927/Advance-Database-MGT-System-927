## Tranaction
```sql
- SETUP: Create table and insert sample data
-- ==========================================
CREATE TABLE accounts (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    balance INT
);

-- Insert initial sample records (Added Bob for transfer examples)
INSERT INTO accounts (id, name, balance) VALUES 
(1, 'Alice', 1000),
(2, 'Bob', 1000);
```

- ==========================================
### 1. INTRODUCTION TO TRANSACTIONS
 **Objective:** To understand the basic commands for transaction control and how to start, commit, or rollback transactions.
- Create a sample table called accounts with columns id, name, and balance.
- Insert a few sample records into the accounts table.
```sql
-- Start a transaction
BEGIN;

-- Insert a record into the accounts table
INSERT INTO accounts (id, name, balance) VALUES (3, 'Charlie', 1000);

-- Verify that the record has been inserted (in the same session)
SELECT * FROM accounts WHERE id = 3;

-- Commit the transaction to save changes permanently
COMMIT;

-- Verify that the record persists even after the transaction is committed
SELECT * FROM accounts WHERE id = 3;
```

-- ==========================================
### 2. ENSURING ATOMICITY (Rollback)
**Objective:** To learn how atomicity ensures that a transaction is either fully completed or fully rolled back in case of failure.
- Simulate a banking system where a transfer of money occurs between two accounts.
```sql
-- Start a transaction
BEGIN;

-- Deduct money from one account (Alice)
UPDATE accounts SET balance = balance - 500 WHERE name = 'Alice';

-- Simulate a failure before the money is added to another account by rolling back
ROLLBACK;

-- Verify that Alice’s balance remains the same after the rollback
SELECT * FROM accounts WHERE name = 'Alice';
```

-- ==========================================
### 3. CONSISTENCY
**Objective:** To ensure that the database is in a valid state before and after the transaction.
- Modify account balances while maintaining consistency (the sum of all balances must remain the same).
```sql
-- Check the total balance in the system before the transaction
SELECT SUM(balance) AS total_balance_before FROM accounts;

-- Start a transaction to transfer money
BEGIN;

-- Modify account balances while maintaining consistency
UPDATE accounts SET balance = balance - 300 WHERE name = 'Alice'; 
UPDATE accounts SET balance = balance + 300 WHERE name = 'Bob';

-- Commit the transaction
COMMIT;

-- Check if the total balance remains consistent (should match the previous sum)
SELECT SUM(balance) AS total_balance_after FROM accounts;
```

-- ==========================================
### 4. ISOLATION
**Objective:** Understand how isolation levels affect concurrent transactions.
- Perform two transactions in parallel and explore the effect of different isolation levels (e.g., READ COMMITTED, SERIALIZABLE).
```sql
-- NOTE: To test this properly, run these commands in two separate database sessions.

-- [SESSION 1] Begin a transaction and modify a record
BEGIN;
UPDATE accounts SET balance = balance + 100 WHERE name = 'Alice';
-- (Do not commit in Session 1 yet)

-- [SESSION 2] Before Session 1 commits, try to read Alice's balance
SELECT * FROM accounts WHERE name = 'Alice';

-- Test the behavior under different isolation levels
SET TRANSACTION ISOLATION LEVEL READ COMMITTED; 
-- OR
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
```

-- ==========================================
### 5. DURABILITY
**Objective:** Ensure that changes made by a committed transaction persist even after a system failure.
- Simulate a system crash or restart and verify the durability of committed transactions.
```sql
-- Begin a transaction and make updates
BEGIN;

UPDATE accounts SET balance = balance - 200 WHERE name = 'Alice'; 

-- Commit the transaction (ensures changes are saved to disk)
COMMIT;

-- (Simulate a crash: shutdown/restart the database server manually here)

-- After restarting, check if the changes persist
SELECT * FROM accounts WHERE name = 'Alice';
```