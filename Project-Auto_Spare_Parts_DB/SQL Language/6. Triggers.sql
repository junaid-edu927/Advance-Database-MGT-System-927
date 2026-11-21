-- 6. TRIGGERS
-- =====================================================================

-- Trigger 1: BEFORE INSERT - Prevents sale if stock is insufficient
DELIMITER //
CREATE TRIGGER trg_CheckStockBeforeSale
BEFORE INSERT ON Sale_Items
FOR EACH ROW
BEGIN
    DECLARE current_stock INT;
    SELECT stock_quantity INTO current_stock FROM Parts WHERE part_id = NEW.part_id;
    
    IF current_stock < NEW.quantity THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Error: Insufficient stock for this part!';
    END IF;
END //
DELIMITER ;



-- Trigger 2: AFTER INSERT - Automatically deducts stock after a successful sale
DELIMITER //
CREATE TRIGGER trg_DeductStockAfterSale
AFTER INSERT ON Sale_Items
FOR EACH ROW
BEGIN
    UPDATE Parts 
    SET stock_quantity = stock_quantity - NEW.quantity
    WHERE part_id = NEW.part_id;
END //
DELIMITER ;