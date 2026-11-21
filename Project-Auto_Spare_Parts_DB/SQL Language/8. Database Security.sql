-- 8. DATABASE SECURITY
-- =====================================================================
-- Create a dedicated application user (Requires root/admin privileges to execute)
CREATE USER IF NOT EXISTS 'app_user'@'localhost' IDENTIFIED BY 'SecurePass@123';

-- Grant only necessary privileges (SELECT, INSERT, UPDATE) to the app user
GRANT SELECT, INSERT, UPDATE ON AutoSparePartsDB.* TO 'app_user'@'localhost';

-- Explicitly REVOKE dangerous privileges to prevent accidental data loss
REVOKE DELETE, DROP, ALTER, CREATE ON AutoSparePartsDB.* FROM 'app_user'@'localhost';

-- Apply privilege changes
FLUSH PRIVILEGES;