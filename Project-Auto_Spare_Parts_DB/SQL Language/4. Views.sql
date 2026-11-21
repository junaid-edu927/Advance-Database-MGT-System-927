-- 4. VIEWS (Before and After Project States)
-- =====================================================================
-- View 1: "Before" State - Shows parts with high/initial stock levels (Before heavy sales)
CREATE VIEW vw_Inventory_Before_Sale AS
SELECT part_id, part_name, category, stock_quantity, price
FROM Parts
WHERE stock_quantity > 30;

-- View 2: "After" State - Shows parts with depleted stock levels (After sales have occurred)
CREATE VIEW vw_Inventory_After_Sale AS
SELECT part_id, part_name, category, stock_quantity, price
FROM Parts
WHERE stock_quantity <= 30;

-- Querying the views to see the output:
-- SELECT * FROM vw_Inventory_Before_Sale;
-- SELECT * FROM vw_Inventory_After_Sale;