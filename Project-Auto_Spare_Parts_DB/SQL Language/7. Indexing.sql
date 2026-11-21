-- 7. INDEXING
-- =====================================================================
-- Improves query performance for frequently searched columns
CREATE INDEX idx_part_name ON Parts(part_name);
CREATE INDEX idx_part_category ON Parts(category);
CREATE INDEX idx_sale_date ON Sales(sale_date);
CREATE INDEX idx_customer_phone ON Customers(phone);

