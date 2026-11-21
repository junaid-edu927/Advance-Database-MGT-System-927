-- Q1: Grouping - Calculate total stock and average price per category
SELECT category, 
       SUM(stock_quantity) AS total_stock, 
       AVG(price) AS avg_price 
FROM Parts 
GROUP BY category;

-- Q2: Grouping - Calculate total revenue generated per part category
SELECT p.category, 
       SUM(si.quantity * si.unit_price) AS total_revenue 
FROM Sale_Items si
JOIN Parts p ON si.part_id = p.part_id
GROUP BY p.category;

-- Q3: Grouping with HAVING - Find staff members who have processed MORE than 3 sales
SELECT u.username, 
       COUNT(s.sale_id) AS total_sales_processed 
FROM Users u
JOIN Sales s ON u.user_id = s.user_id
GROUP BY u.username
HAVING COUNT(s.sale_id) > 3;

-- Q4: View Query - Group the previously created VIEW to count low-stock items per category
SELECT category, COUNT(*) AS depleted_items_count 
FROM vw_Inventory_After_Sale 
GROUP BY category;