# Auto Spare Parts Management System

## 1. Project Overview
A database designed to manage the inventory, sales, and customer data of an auto spare parts business. This project serves as an Advanced Database Management System (DBMS) mini-project, demonstrating robust database design, advanced SQL features.

---

## 2. DBMS to be Used
- **Database**: MySQL 

---

## 3. Main Tables / Entities
| Table Name | Description | Key Attributes |
|------------|-------------|----------------|
| `Users` | System users (Admin, Sales Staff) | `user_id`, `username`, `password_hash`, `role`, `created_at` |
| `Customers` | Registered or walk-in customers | `customer_id`, `name`, `phone`, `email`, `address` |
| `Parts` | Auto spare parts inventory | `part_id`, `part_name`, `category`, `price`, `stock_quantity`, `manufacturer` |
| `Sales` | Header record of a sale transaction | `sale_id`, `customer_id`, `user_id`, `sale_date`, `total_amount` |
| `Sale_Items` | Line items for each sale | `sale_item_id`, `sale_id`, `part_id`, `quantity`, `unit_price` |

---

## 4. Advanced Concepts Implemented
- **Transactions**: Ensures ACID properties during sales. Deducting inventory and recording the sale happen atomically.
- **Stored Procedures**: `sp_AddNewPart` and `sp_GetMonthlyRevenue` to encapsulate complex business logic within the database.
- **Triggers**: 
  - `BEFORE INSERT` on `Sale_Items` to validate if requested `quantity <= stock_quantity`.
  - `AFTER INSERT` on `Sale_Items` to automatically decrement the `stock_quantity` in the `Parts` table.
- **Indexing**: B-Tree indexes on `Parts(part_name)`, `Sales(sale_date)`, and `Customers(phone)` to optimize search and reporting queries.
- **Views**: `vw_LowStockAlert` (parts with `stock_quantity < 10`) and `vw_MonthlySalesSummary` for quick dashboard reporting.
- **Database Security**: Parameterized queries (preventing SQL injection), role-based access control (RBAC), and SHA-256 hashed passwords.

---

## 5. Expected Outcome
The completed project will demonstrate a fully functional, secure, and optimized database design for managing auto spare parts. It will showcase:
1. **Data Integrity**: Enforced via constraints and triggers.
2. **Performance**: Optimized queries using indexing and views.
3. **Maintainability**: Business logic encapsulated in stored procedures.
4. **User Experience**: A clean, responsive UI for seamless inventory and sales management.

---