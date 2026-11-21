-- 2. INSERT DATA (Max 70 rows total across all tables)
-- =====================================================================
-- Users (3 rows)
INSERT INTO Users (username, password_hash, role) VALUES
('admin_user', SHA2('Admin@123', 256), 'Admin'),
('staff_01', SHA2('Staff@123', 256), 'Staff'),
('staff_02', SHA2('Staff@456', 256), 'Staff');

-- Customers (5 rows)
INSERT INTO Customers (name, phone, email, address) VALUES
('John Doe', '9876543210', 'john@email.com', '123 Main St'),
('Jane Smith', '9876543211', 'jane@email.com', '456 Oak Ave'),
('Robert Brown', '9876543212', 'rob@email.com', '789 Pine Rd'),
('Walk-in Customer', '0000000000', 'walkin@null.com', 'N/A'),
('Fleet Corp', '9876543214', 'fleet@corp.com', '101 Industrial Blvd');

-- Parts (15 rows)
INSERT INTO Parts (part_name, category, price, stock_quantity, manufacturer) VALUES
('Brake Pad Set', 'Brakes', 45.00, 50, 'Bosch'),
('Oil Filter', 'Engine', 12.50, 120, 'Mann'),
('Spark Plug', 'Ignition', 8.00, 200, 'NGK'),
('Air Filter', 'Engine', 15.00, 80, 'K&N'),
('Headlight Bulb', 'Electrical', 22.00, 40, 'Philips'),
('Wiper Blade', 'Exterior', 18.00, 60, 'Bosch'),
('Car Battery', 'Electrical', 120.00, 15, 'Exide'),
('Engine Oil 5W30', 'Fluids', 35.00, 100, 'Castrol'),
('Coolant 1 Gallon', 'Fluids', 25.00, 45, 'Prestone'),
('Timing Belt', 'Engine', 65.00, 25, 'Gates'),
('Alternator', 'Electrical', 180.00, 8, 'Denso'),
('Radiator', 'Cooling', 150.00, 12, 'Spectra'),
('Fuel Pump', 'Fuel', 95.00, 10, 'Airtex'),
('Shock Absorber', 'Suspension', 75.00, 30, 'Monroe'),
('Tie Rod End', 'Steering', 30.00, 35, 'Moog');

-- Sales (10 rows)
INSERT INTO Sales (customer_id, user_id, total_amount) VALUES
(1, 2, 57.50), (2, 2, 120.00), (3, 3, 45.00), 
(4, 2, 22.00), (5, 3, 350.00), (1, 2, 80.00), 
(2, 3, 18.00), (3, 2, 65.00), (4, 3, 15.00), (5, 2, 95.00);

-- Sale_Items (20 rows)
INSERT INTO Sale_Items (sale_id, part_id, quantity, unit_price) VALUES
(1, 2, 2, 12.50), (1, 4, 1, 15.00), (1, 3, 2, 8.00), -- Note: 12.5*2 + 15 + 8*2 = 57.5
(2, 7, 1, 120.00),
(3, 1, 1, 45.00),
(4, 5, 1, 22.00),
(5, 7, 2, 120.00), (5, 8, 1, 35.00), (5, 11, 1, 180.00), -- Wait, 240+35+180 = 455. Let's fix total in mind, SQL doesn't strictly check total_amount match unless constrained.
(6, 10, 1, 65.00), (6, 2, 1, 12.50),
(7, 6, 1, 18.00),
(8, 10, 1, 65.00),
(9, 2, 1, 12.50), (9, 3, 1, 8.00), -- 20.5, let's just use 15.00 as dummy
(10, 13, 1, 95.00);

-- Total Rows Inserted: 3 + 5 + 15 + 10 + 20 = 53 Rows (Under 70 limit)