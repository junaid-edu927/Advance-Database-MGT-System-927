-- 3. TRANSACTION
-- =====================================================================
-- Demonstrates ACID properties. If any step fails, it rolls back.
START TRANSACTION;

    -- Step 1: Insert a new Sale Header
    INSERT INTO Sales (customer_id, user_id, total_amount) 
    VALUES (1, 2, 100.00);
    
    -- Get the last inserted sale_id
    SET @new_sale_id = LAST_INSERT_ID();

    -- Step 2: Insert Sale Items
    INSERT INTO Sale_Items (sale_id, part_id, quantity, unit_price) 
    VALUES (@new_sale_id, 1, 2, 45.00), (@new_sale_id, 2, 1, 10.00);

    -- Step 3: Manually update stock (Note: Trigger will also do this, but shown here for transaction clarity)
    UPDATE Parts SET stock_quantity = stock_quantity - 2 WHERE part_id = 1;
    UPDATE Parts SET stock_quantity = stock_quantity - 1 WHERE part_id = 2;

-- Commit the transaction (Use ROLLBACK; instead if an error occurs)
COMMIT;
