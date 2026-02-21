USE cityblocksnew;


-- QUERY 1: Which properties have the lowest occupancy rates?
-- Identifies properties with vacant units to prioritize marketing and maintenance efforts.
SELECT 
    p.pid,
    p.street_name,
    COUNT(DISTINCT u.unit_id) as total_units,
    COUNT(DISTINCT CASE WHEN l.lease_id IS NOT NULL THEN u.unit_id END) as occupied_units,
    COUNT(DISTINCT CASE WHEN l.lease_id IS NULL THEN u.unit_id END) as vacant_units,
    ROUND(
        COUNT(DISTINCT CASE WHEN l.lease_id IS NOT NULL THEN u.unit_id END) / 
        COUNT(DISTINCT u.unit_id) * 100, 2
    ) as occupancy_rate_percent
FROM Property p
JOIN Unit u ON p.pid = u.pid
LEFT JOIN Lease l ON u.unit_id = l.unit_id AND l.lease_status = 'Active'
GROUP BY p.pid, p.street_name
ORDER BY occupancy_rate_percent ASC;

-- QUERY 2: Which tenants owe the most money in overdue rent?
-- Identifies delinquent tenants requiring collection follow-up and calculates amounts owed.
SELECT 
    t.tenant_name,
    l.lease_id,
    l.monthly_rent,
    MAX(py.payment_date) as last_payment_date,
    DATEDIFF(CURDATE(), DATE_ADD(MAX(py.payment_date), INTERVAL 1 MONTH)) as days_overdue,
    l.monthly_rent * DATEDIFF(CURDATE(), DATE_ADD(MAX(py.payment_date), INTERVAL 1 MONTH)) / 30 as estimated_owed
FROM Lease l
JOIN Tenant t ON l.tenant_id = t.tenant_id
LEFT JOIN Payment py ON l.lease_id = py.lease_id
WHERE l.lease_status = 'Active'
GROUP BY l.lease_id
HAVING days_overdue > 0
ORDER BY days_overdue DESC;



-- QUERY 3: Which Boston neighborhood has the highest total property value?
-- Compares property values across neighborhoods and gets the one with highest property value for market analysis and investment decisions.
SELECT 
    n.neighborhood_name,
    COUNT(p.pid) as total_properties,
    AVG(a.total_value) as avg_property_value,
    MAX(a.total_value) as highest_value,
    MIN(a.total_value) as lowest_value,
    SUM(a.total_value) as neighborhood_total_value
FROM Neighborhood n
LEFT JOIN Property p ON n.neighborhood_id = p.neighborhood_id
LEFT JOIN Assessment a ON p.pid = a.pid
GROUP BY n.neighborhood_id, n.neighborhood_name
ORDER BY neighborhood_total_value DESC
LIMIT 1;

-- QUERY 4: Which properties generate the most monthly rental income?
-- Tracks expected rental revenue and actual payments received per property.

SELECT 
    p.pid, p.street_name, p.zip_code,
    COUNT(DISTINCT l.lease_id) as active_leases,
    SUM(l.monthly_rent) as total_monthly_rent,
    (SELECT SUM(amount) 
     FROM Payment py 
     WHERE py.lease_id IN (
         SELECT l2.lease_id 
         FROM Lease l2 
         WHERE l2.unit_id IN (
             SELECT u2.unit_id 
             FROM Unit u2 
             WHERE u2.pid = p.pid
         )
     )) as total_payments_received
FROM Property p
LEFT JOIN Unit u ON p.pid = u.pid
LEFT JOIN Lease l ON u.unit_id = l.unit_id AND l.lease_status = 'Active'
GROUP BY p.pid, p.street_name, p.zip_code
HAVING active_leases > 0
ORDER BY total_monthly_rent DESC;


-- QUERY 5: What are the contact details for all current tenants?
-- Provides a reference for tenant communication during times where need to contact tenants.
SELECT 
    l.lease_id,
    t.tenant_name,
    t.phone,
    t.email,
    u.unit_number,
    p.street_name,
    p.zip_code,
    l.monthly_rent,
    l.start_date,
    l.end_date,
    l.lease_status
FROM Lease l
JOIN Tenant t ON l.tenant_id = t.tenant_id
JOIN Unit u ON l.unit_id = u.unit_id
JOIN Property p ON u.pid = p.pid
WHERE l.lease_status = 'Active'
ORDER BY l.start_date DESC;


-- QUERY 6: What is each property owner's total portfolio value and tax obligation?
-- Summarizes owner portfolios with total valuations and annual tax liabilities.

SELECT 
    o.owner_id,
    o.owner_name,
    COUNT(DISTINCT p.pid) as total_properties,
    SUM(a.total_value) as portfolio_value,
    AVG(a.total_value) as avg_property_value,
    SUM(a.gross_tax) as total_annual_tax,
    GROUP_CONCAT(DISTINCT p.street_name ORDER BY p.street_name SEPARATOR ', ') as property_addresses
FROM Owner o
LEFT JOIN Property p ON o.owner_id = p.owner_id
LEFT JOIN Assessment a ON p.pid = a.pid
GROUP BY o.owner_id, o.owner_name
HAVING total_properties > 0
ORDER BY portfolio_value DESC;




-- QUERY 7: Trigger - Auto-expire leases when their end date passes
-- Automatically updates lease status and logs all changes for tracking.

CREATE TABLE IF NOT EXISTS LeaseStatusLog (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    lease_id INT,
    old_status VARCHAR(20),
    new_status VARCHAR(20),
    change_reason VARCHAR(100),
    change_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_lease_id (lease_id)
);

DELIMITER $$

CREATE TRIGGER IF NOT EXISTS update_expired_leases
BEFORE UPDATE ON Lease
FOR EACH ROW
BEGIN
    IF NEW.end_date < CURDATE() AND OLD.lease_status != 'Expired' THEN
        SET NEW.lease_status = 'Expired';
        INSERT INTO LeaseStatusLog (lease_id, old_status, new_status, change_reason)
        VALUES (NEW.lease_id, OLD.lease_status, 'Expired', 'Auto-marked expired');
    END IF;
END$$

DELIMITER ;


UPDATE Lease SET lease_status = 'Active' WHERE lease_id = 1;
SELECT * FROM LeaseStatusLog ORDER BY log_id DESC;

