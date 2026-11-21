-- Q1: Check if a specific part exists in the inventory (Validation/Existence Check)
SELECT IF(
    EXISTS(SELECT 1 FROM Parts WHERE part_name = 'Brake Pad Set'), 
    'Part Exists in Inventory', 
    'Part Not Found'
) AS Status_Check;

-- Q2: Check for duplicate phone numbers in the Customers table (Data Integrity Check)
SELECT phone, COUNT(*) AS duplicate_count 
FROM Customers 
GROUP BY phone 
HAVING COUNT(*) > 1;

-- Q3: Check current stock levels against a minimum safety threshold (e.g., < 10 units)
SELECT part_id, part_name, stock_quantity, 
       IF(stock_quantity < 10, 'CRITICAL: Restock Required', 'Stock OK') AS Restock_Status
FROM Parts;