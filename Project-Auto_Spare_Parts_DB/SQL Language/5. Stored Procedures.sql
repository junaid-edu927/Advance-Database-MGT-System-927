-- 5. STORED PROCEDURES
-- =====================================================================
-- Procedure 1: Get total revenue for a specific category
DELIMITER //
CREATE PROCEDURE sp_GetCategoryRevenue(IN p_category VARCHAR(50))
BEGIN
    SELECT p.category, SUM(si.quantity * si.unit_price) AS total_revenue
    FROM Sale_Items si
    JOIN Parts p ON si.part_id = p.part_id
    WHERE p.category = p_category
    GROUP BY p.category;
END //
DELIMITER ;



-- Procedure 2: Add a new part to inventory
DELIMITER //
CREATE PROCEDURE sp_AddNewPart(
    IN p_name VARCHAR(100), IN p_cat VARCHAR(50), 
    IN p_price DECIMAL(10,2), IN p_stock INT, IN p_manuf VARCHAR(100)
)
BEGIN
    INSERT INTO Parts (part_name, category, price, stock_quantity, manufacturer)
    VALUES (p_name, p_cat, p_price, p_stock, p_manuf);
END //
DELIMITER ;

-- Execution Example: CALL sp_GetCategoryRevenue('Engine');
