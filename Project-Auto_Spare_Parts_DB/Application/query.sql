-- Q2: Grouping - Calculate total revenue generated per part category
SELECT p.category, 
       SUM(si.quantity * si.unit_price) AS total_revenue 
FROM Sale_Items si
JOIN Parts p ON si.part_id = p.part_id
GROUP BY p.category;
