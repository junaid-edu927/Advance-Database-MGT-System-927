-- Q1: Display all available parts (stock > 0) sorted alphabetically
SELECT part_name, category, price, stock_quantity 
FROM Parts 
WHERE stock_quantity > 0 
ORDER BY part_name ASC;

-- Q2: Display sales details along with customer names using JOIN
SELECT s.sale_id, c.name AS customer_name, s.sale_date, s.total_amount 
FROM Sales s
JOIN Customers c ON s.customer_id = c.customer_id;

-- Q3: Display parts supplied by a specific manufacturer (e.g., 'Bosch')
SELECT part_name, category, price, manufacturer 
FROM Parts 
WHERE manufacturer = 'Bosch';

-- Q4: Display the 5 most recent sales transactions
SELECT sale_id, customer_id, user_id, sale_date, total_amount 
FROM Sales 
ORDER BY sale_date DESC 
LIMIT 5;

-- Q5: Display 'Engine' category parts sorted by price (highest to lowest)
SELECT part_name, price, stock_quantity 
FROM Parts 
WHERE category = 'Engine' 
ORDER BY price DESC;

-- Q6: Display sales records along with the staff member who processed them
SELECT s.sale_id, u.username AS staff_name, u.role, s.sale_date 
FROM Sales s
JOIN Users u ON s.user_id = u.user_id;

-- Q7: Display parts that have NEVER been sold (using LEFT JOIN)
SELECT p.part_id, p.part_name, p.stock_quantity 
FROM Parts p
LEFT JOIN Sale_Items si ON p.part_id = si.part_id
WHERE si.sale_item_id IS NULL;

-- Q8: Display parts within a specific price range ($10 to $50)
SELECT part_name, category, price 
FROM Parts 
WHERE price BETWEEN 10.00 AND 50.00;