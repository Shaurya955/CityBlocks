-- Create the database 
DROP DATABASE IF EXISTS CityBlocksNew;
CREATE DATABASE CityBlocksNew;
USE CityBlocksNew;

DROP TABLE IF EXISTS Payment;
DROP TABLE IF EXISTS Lease;
DROP TABLE IF EXISTS Tenant;
DROP TABLE IF EXISTS Assessment;
DROP TABLE IF EXISTS Unit;
DROP TABLE IF EXISTS Property;
DROP TABLE IF EXISTS LandUse;
DROP TABLE IF EXISTS Neighborhood;
DROP TABLE IF EXISTS Owner;

-- Table 1: Owner
CREATE TABLE Owner (
    owner_id INT PRIMARY KEY AUTO_INCREMENT,
    owner_name VARCHAR(100) NOT NULL,
    mail_addressee VARCHAR(200),
    mail_street_address VARCHAR(200),
    mail_city VARCHAR(100),
    mail_state CHAR(2),
    mail_zip_code VARCHAR(10),
    own_occ CHAR(1),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_owner_name (owner_name)
);


-- Table 2: Neighborhood

CREATE TABLE Neighborhood (
    neighborhood_id INT PRIMARY KEY AUTO_INCREMENT,
    neighborhood_name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_neighborhood_name (neighborhood_name)
);


-- Table 3: LandUse

CREATE TABLE LandUse (
    lu_code VARCHAR(50) PRIMARY KEY,
    luc_numeric INT,
    lu_desc VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_lu_desc (lu_desc)
);


-- Table 4: Property

CREATE TABLE Property (
    pid VARCHAR(50) PRIMARY KEY,
    owner_id INT NOT NULL,
    neighborhood_id INT NOT NULL,
    lu_code VARCHAR(50) NOT NULL,
    gis_id VARCHAR(45),
    street_number VARCHAR(10),
    street_name VARCHAR(100),
    zip_code VARCHAR(10),
    land_sf INT,
    living_area INT,
    res_units INT,
    bldg_type VARCHAR(45),
    yr_built INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (owner_id) REFERENCES Owner(owner_id) ON DELETE RESTRICT,
    FOREIGN KEY (neighborhood_id) REFERENCES Neighborhood(neighborhood_id) ON DELETE RESTRICT,
    FOREIGN KEY (lu_code) REFERENCES LandUse(lu_code) ON DELETE RESTRICT,
    INDEX idx_owner_id (owner_id),
    INDEX idx_neighborhood_id (neighborhood_id),
    INDEX idx_lu_code (lu_code),
    INDEX idx_street_name (street_name),
    INDEX idx_zip_code (zip_code)
);

-- Table 5: Unit

CREATE TABLE Unit (
    unit_id INT PRIMARY KEY AUTO_INCREMENT,
    pid VARCHAR(50) NOT NULL,
    unit_number VARCHAR(20),
    floor INT,
    bedrooms INT,
    bathrooms INT,
    square_feet INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (pid) REFERENCES Property(pid) ON DELETE CASCADE,
    INDEX idx_pid (pid),
    INDEX idx_unit_number (unit_number)
);


-- Table 6: Assessment

CREATE TABLE Assessment (
    assessment_id INT PRIMARY KEY AUTO_INCREMENT,
    pid VARCHAR(50) NOT NULL,
    tax_year INT NOT NULL,
    land_value DECIMAL(10, 2),
    bldg_value DECIMAL(10, 2),
    total_value DECIMAL(10, 2),
    gross_tax DECIMAL(10, 2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (pid) REFERENCES Property(pid) ON DELETE CASCADE,
    INDEX idx_pid (pid),
    INDEX idx_tax_year (tax_year),
    UNIQUE KEY unique_property_year (pid, tax_year)
);


-- Table 7: Tenant

CREATE TABLE Tenant (
    tenant_id INT PRIMARY KEY AUTO_INCREMENT,
    tenant_name VARCHAR(200) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_tenant_name (tenant_name),
    INDEX idx_email (email)
);


-- Table 8: Lease

CREATE TABLE Lease (
    lease_id INT PRIMARY KEY AUTO_INCREMENT,
    unit_id INT NOT NULL,
    tenant_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    monthly_rent DECIMAL(10, 2),
    security_deposit DECIMAL(10, 2),
    lease_status VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (unit_id) REFERENCES Unit(unit_id) ON DELETE RESTRICT,
    FOREIGN KEY (tenant_id) REFERENCES Tenant(tenant_id) ON DELETE RESTRICT,
    INDEX idx_unit_id (unit_id),
    INDEX idx_tenant_id (tenant_id),
    INDEX idx_start_date (start_date)
);


-- Table 9: Payment

CREATE TABLE Payment (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    lease_id INT NOT NULL,
    payment_date DATE NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    payment_method VARCHAR(20),
    notes VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (lease_id) REFERENCES Lease(lease_id) ON DELETE CASCADE,
    INDEX idx_lease_id (lease_id),
    INDEX idx_payment_date (payment_date)
);



-- CityBlocks Database - Loaded through LOAD DATA INFILE
-- Clean and Load Boston property report dataset CSV 


-- Load unique neighborhoods 
LOAD DATA INFILE 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\fy2025-property-assessment-data_12_30_2024.csv'
IGNORE INTO TABLE Neighborhood
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@pid, @oc_id, @gis_id, @st_num, @st_num2, @st_name, @unit_num, @city, @zip_code, @bldg_seq, @num_bldgs, @luc, @lu, @lu_desc, @bldg_type, @own_occ, @owner, @mail_addressee, @mail_street_address, @mail_city, @mail_state, @mail_zip_code, @res_floor, @cd_floor, @res_units, @com_units, @rc_units, @land_sf, @gross_area, @living_area, @land_value, @bldg_value, @sfyi_value, @total_value, @gross_tax, @yr_built, @yr_remodel, @structure_class, @roof_structure, @roof_cover, @int_wall, @ext_fnished, @int_cond, @ext_cond, @overall_cond, @bed_rms, @full_bth, @hlf_bth, @kitchens, @tt_rms, @bdrm_cond, @bthrm_style1, @bthrm_style2, @bthrm_style3, @kitchen_type, @kitchen_style1, @kitchen_style2, @kitchen_style3, @heat_type, @heat_system, @ac_type, @fireplaces, @orientation, @num_parking, @prop_view, @corner_unit)
SET neighborhood_name = @city;



-- Load unique land use codes 
LOAD DATA INFILE 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\fy2025-property-assessment-data_12_30_2024.csv'
IGNORE INTO TABLE LandUse
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@pid, @oc_id, @gis_id, @st_num, @st_num2, @st_name, @unit_num, @city, @zip_code, @bldg_seq, @num_bldgs, @luc, @lu, @lu_desc, @bldg_type, @own_occ, @owner, @mail_addressee, @mail_street_address, @mail_city, @mail_state, @mail_zip_code, @res_floor, @cd_floor, @res_units, @com_units, @rc_units, @land_sf, @gross_area, @living_area, @land_value, @bldg_value, @sfyi_value, @total_value, @gross_tax, @yr_built, @yr_remodel, @structure_class, @roof_structure, @roof_cover, @int_wall, @ext_fnished, @int_cond, @ext_cond, @overall_cond, @bed_rms, @full_bth, @hlf_bth, @kitchens, @tt_rms, @bdrm_cond, @bthrm_style1, @bthrm_style2, @bthrm_style3, @kitchen_type, @kitchen_style1, @kitchen_style2, @kitchen_style3, @heat_type, @heat_system, @ac_type, @fireplaces, @orientation, @num_parking, @prop_view, @corner_unit)
SET lu_code = @luc, lu_desc = @lu_desc;


-- Load unique owners 
LOAD DATA INFILE 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\fy2025-property-assessment-data_12_30_2024.csv'
IGNORE INTO TABLE Owner
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@pid, @oc_id, @gis_id, @st_num, @st_num2, @st_name, @unit_num, @city, @zip_code, @bldg_seq, @num_bldgs, @luc, @lu, @lu_desc, @bldg_type, @own_occ, @owner, @mail_addressee, @mail_street_address, @mail_city, @mail_state, @mail_zip_code, @res_floor, @cd_floor, @res_units, @com_units, @rc_units, @land_sf, @gross_area, @living_area, @land_value, @bldg_value, @sfyi_value, @total_value, @gross_tax, @yr_built, @yr_remodel, @structure_class, @roof_structure, @roof_cover, @int_wall, @ext_fnished, @int_cond, @ext_cond, @overall_cond, @bed_rms, @full_bth, @hlf_bth, @kitchens, @tt_rms, @bdrm_cond, @bthrm_style1, @bthrm_style2, @bthrm_style3, @kitchen_type, @kitchen_style1, @kitchen_style2, @kitchen_style3, @heat_type, @heat_system, @ac_type, @fireplaces, @orientation, @num_parking, @prop_view, @corner_unit)
SET owner_name = @owner, mail_addressee = @mail_addressee, mail_street_address = @mail_street_address, mail_city = @mail_city, mail_state = @mail_state, mail_zip_code = @mail_zip_code, own_occ = @own_occ;


-- MOCK DATA FOR UNIT, TENANT, LEASE, PAYMENT

-- Insert sample Tenants
INSERT INTO Tenant (tenant_name, phone, email) VALUES
('John Smith', '617-555-0101', 'john.smith@email.com'),
('Sarah Johnson', '617-555-0102', 'sarah.johnson@email.com'),
('Michael Chen', '617-555-0103', 'michael.chen@email.com'),
('Emily Davis', '617-555-0104', 'emily.davis@email.com'),
('Robert Wilson', '617-555-0105', 'robert.wilson@email.com'),
('Jessica Martinez', '617-555-0106', 'jessica.martinez@email.com'),
('David Brown', '617-555-0107', 'david.brown@email.com'),
('Lisa Anderson', '617-555-0108', 'lisa.anderson@email.com'),
('James Taylor', '617-555-0109', 'james.taylor@email.com'),
('Jennifer White', '617-555-0110', 'jennifer.white@email.com');


-- Insert sample properties
INSERT INTO Property (pid, owner_id, neighborhood_id, lu_code, gis_id, street_number, street_name, zip_code, land_sf, living_area, res_units, bldg_type, yr_built) 
VALUES 
('PROP001', 1, 1, (SELECT lu_code FROM LandUse LIMIT 1), 'GIS001', '123', 'Main Street', '02101', 5000, 2500, 1, 'Single Family', 1950),
('PROP002', 2, 1, (SELECT lu_code FROM LandUse LIMIT 1), 'GIS002', '456', 'Elm Street', '02108', 6000, 3000, 2, 'Multi-Family', 1960),
('PROP003', 3, 1, (SELECT lu_code FROM LandUse LIMIT 1), 'GIS003', '789', 'Oak Avenue', '02109', 4500, 2200, 1, 'Single Family', 1970),
('PROP004', 4, 1, (SELECT lu_code FROM LandUse LIMIT 1), 'GIS004', '321', 'Pine Road', '02110', 7000, 3500, 3, 'Multi-Family', 1980),
('PROP005', 5, 1, (SELECT lu_code FROM LandUse LIMIT 1), 'GIS005', '654', 'Maple Lane', '02111', 5500, 2800, 1, 'Single Family', 1975),
('PROP006', 1, 1, (SELECT lu_code FROM LandUse LIMIT 1), 'GIS006', '987', 'Cedar Street', '02112', 6500, 3200, 2, 'Multi-Family', 1985),
('PROP007', 2, 1, (SELECT lu_code FROM LandUse LIMIT 1), 'GIS007', '147', 'Birch Road', '02113', 5000, 2500, 1, 'Single Family', 1990),
('PROP008', 3, 1, (SELECT lu_code FROM LandUse LIMIT 1), 'GIS008', '258', 'Spruce Avenue', '02114', 7500, 3800, 3, 'Multi-Family', 1995),
('PROP009', 4, 1, (SELECT lu_code FROM LandUse LIMIT 1), 'GIS009', '369', 'Willow Lane', '02115', 4800, 2400, 1, 'Single Family', 2000),
('PROP010', 5, 1, (SELECT lu_code FROM LandUse LIMIT 1), 'GIS010', '741', 'Ash Road', '02116', 6800, 3400, 2, 'Multi-Family', 2005);

-- Insert sample assessments
INSERT INTO Assessment (pid, tax_year, land_value, bldg_value, total_value, gross_tax)
VALUES 
('PROP001', 2025, 150000.00, 250000.00, 400000.00, 9200.00),
('PROP002', 2025, 180000.00, 320000.00, 500000.00, 11500.00),
('PROP003', 2025, 140000.00, 210000.00, 350000.00, 8050.00),
('PROP004', 2025, 210000.00, 390000.00, 600000.00, 13800.00),
('PROP005', 2025, 165000.00, 285000.00, 450000.00, 10350.00),
('PROP006', 2025, 195000.00, 355000.00, 550000.00, 12650.00),
('PROP007', 2025, 150000.00, 250000.00, 400000.00, 9200.00),
('PROP008', 2025, 225000.00, 425000.00, 650000.00, 14950.00),
('PROP009', 2025, 145000.00, 235000.00, 380000.00, 8740.00),
('PROP010', 2025, 205000.00, 345000.00, 550000.00, 12650.00);

-- Insert units
INSERT INTO Unit (pid, unit_number, floor, bedrooms, bathrooms, square_feet) VALUES
('PROP001', 'Unit-A', 1, 2, 1, 850),
('PROP002', 'Unit-A', 1, 2, 1, 950),
('PROP002', 'Unit-B', 2, 3, 2, 1200),
('PROP003', 'Unit-A', 1, 3, 2, 1100),
('PROP004', 'Unit-A', 1, 2, 1, 900),
('PROP004', 'Unit-B', 2, 2, 1, 900),
('PROP004', 'Unit-C', 3, 1, 1, 700),
('PROP005', 'Unit-A', 1, 2, 1, 850),
('PROP006', 'Unit-A', 1, 3, 2, 1100),
('PROP006', 'Unit-B', 2, 2, 1, 950);

-- Step 1: Add new units WITHOUT assigning leases
INSERT INTO Unit (pid, unit_number, floor, bedrooms, bathrooms, square_feet) VALUES
('PROP001', 'Unit-B', 2, 3, 2, 1150),      -- VACANT
('PROP003', 'Unit-B', 2, 2, 1, 950),       -- VACANT
('PROP005', 'Unit-B', 2, 3, 2, 1200),      -- VACANT
('PROP007', 'Unit-B', 2, 2, 1, 1000),      -- VACANT
('PROP009', 'Unit-B', 2, 3, 2, 1050);      -- VACANT


-- Insert sample Leases
INSERT INTO Lease (unit_id, tenant_id, start_date, end_date, monthly_rent, security_deposit, lease_status) 
VALUES
(1, 1, '2023-01-15', '2025-01-14', 1800.00, 1800.00, 'Active'),
(2, 2, '2023-06-01', '2025-05-31', 1850.00, 1850.00, 'Active'),
(3, 3, '2024-03-15', '2025-03-14', 1400.00, 1400.00, 'Active'),
(4, 4, '2023-11-01', '2025-10-31', 1950.00, 1950.00, 'Active'),
(5, 5, '2024-01-01', '2025-12-31', 2800.00, 2800.00, 'Active'),
(6, 6, '2023-07-01', '2025-06-30', 1800.00, 1800.00, 'Active'),
(7, 7, '2024-02-15', '2026-02-14', 2100.00, 2100.00, 'Active'),
(8, 8, '2023-05-01', '2025-04-30', 1300.00, 1300.00, 'Active'),
(9, 9, '2024-04-01', '2025-03-31', 1900.00, 1900.00, 'Active'),
(10, 10, '2024-05-01', '2026-04-30', 2200.00, 2200.00, 'Active');

SELECT unit_id FROM Unit;


-- Insert sample Payments
INSERT INTO Payment (lease_id, payment_date, amount, payment_method, notes) 
VALUES
(1, '2024-01-15', 1800.00, 'Check', 'January rent'),
(1, '2024-02-15', 1800.00, 'ACH', 'February rent'),
(2, '2024-01-01', 1850.00, 'Credit Card', 'January rent'),
(2, '2024-02-01', 1850.00, 'Credit Card', 'February rent'),
(3, '2024-03-15', 1400.00, 'ACH', 'March rent'),
(4, '2024-01-01', 1950.00, 'Check', 'January rent'),
(5, '2024-01-01', 2800.00, 'Wire', 'January rent'),
(6, '2024-01-01', 1800.00, 'ACH', 'January rent'),
(7, '2024-02-15', 2100.00, 'ACH', 'February rent'),
(8, '2024-01-01', 1300.00, 'Check', 'January rent');


