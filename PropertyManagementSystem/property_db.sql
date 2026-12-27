-- =====================================================================
-- Property Management System - Complete Production Schema (MySQL 8)
-- =====================================================================
CREATE DATABASE IF NOT EXISTS property_db;
USE property_db;

CREATE TABLE IF NOT EXISTS users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'TENANT'
);

CREATE TABLE IF NOT EXISTS properties (
    property_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(120) NOT NULL,
    property_type VARCHAR(50) NOT NULL,
    address VARCHAR(255) NOT NULL,
    city VARCHAR(80) NOT NULL,
    monthly_rent DECIMAL(10,2) NOT NULL,
    bedrooms INT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Available',
    image_path VARCHAR(255) DEFAULT NULL
);

CREATE TABLE IF NOT EXISTS rentals (
    rental_id INT PRIMARY KEY AUTO_INCREMENT,
    property_id INT NOT NULL,
    tenant_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    monthly_rent DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE CASCADE,
    FOREIGN KEY (tenant_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS rental_applications (
    application_id INT PRIMARY KEY AUTO_INCREMENT,
    property_id INT NOT NULL,
    tenant_id INT NOT NULL,
    start_date DATE NOT NULL,
    duration_months INT NOT NULL DEFAULT 12,
    notes VARCHAR(255),
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE CASCADE,
    FOREIGN KEY (tenant_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    rental_id INT NOT NULL,
    tenant_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    billing_month VARCHAR(30) NOT NULL,
    payment_method VARCHAR(50) NOT NULL DEFAULT 'Bank Transfer',
    status VARCHAR(20) NOT NULL DEFAULT 'Paid',
    payment_date DATE NOT NULL,
    FOREIGN KEY (rental_id) REFERENCES rentals(rental_id) ON DELETE CASCADE,
    FOREIGN KEY (tenant_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS maintenance_requests (
    request_id INT PRIMARY KEY AUTO_INCREMENT,
    property_id INT NOT NULL,
    tenant_id INT NOT NULL,
    title VARCHAR(120) NOT NULL,
    description TEXT NOT NULL,
    priority VARCHAR(20) NOT NULL DEFAULT 'Medium',
    status VARCHAR(20) NOT NULL DEFAULT 'Open',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE CASCADE,
    FOREIGN KEY (tenant_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Seed Users (plain-text seed passwords automatically upgrade to PBKDF2-HMAC-SHA256 hash on first login)
INSERT IGNORE INTO users (name, email, password, role) VALUES
('Admin User', 'admin@pms.com', 'admin123', 'ADMIN'),
('John Tenant', 'john@example.com', 'tenant123', 'TENANT'),
('Sarah Connor', 'sarah@example.com', 'tenant123', 'TENANT');

-- Seed Properties with built-in architectural illustrations
INSERT INTO properties (title, property_type, address, city, monthly_rent, bedrooms, status, image_path) VALUES
('Maple Street Townhouse', 'Townhouse', '452 Maple St', 'Austin', 2400.00, 3, 'Occupied', 'images/properties/townhouse.svg'),
('Oakwood Luxury Apartment', 'Apartment', '104 Oakwood Ave', 'Chicago', 1850.00, 2, 'Available', 'images/properties/apartment.svg'),
('Downtown Studio Condo', 'Condo', '12 Wall St, Apt 4B', 'New York', 1950.00, 1, 'Available', 'images/properties/condo.svg'),
('Sunnyvale Suburban House', 'House', '1024 Meadow Ln', 'San Jose', 2950.00, 3, 'Available', 'images/properties/house.svg'),
('Sunset Valley Villa', 'House', '789 Sunset Blvd', 'Los Angeles', 3600.00, 4, 'Available', 'images/properties/house.svg'),
('Riverfront Penthouse', 'Apartment', '88 River Road', 'Seattle', 4200.00, 3, 'Available', 'images/properties/apartment.svg');

-- Seed Active Lease for John Tenant (Maple Street Townhouse)
INSERT INTO rentals (property_id, tenant_id, start_date, end_date, monthly_rent) VALUES
(1, 2, '2026-01-01', '2026-12-31', 2400.00);

-- Seed Sample Pending Application from Sarah Connor
INSERT INTO rental_applications (property_id, tenant_id, start_date, duration_months, notes, status) VALUES
(2, 3, '2027-01-01', 12, 'Relocating for work, clean rental history.', 'Pending');

-- Seed Sample Payment
INSERT INTO payments (rental_id, tenant_id, amount, billing_month, payment_method, status, payment_date) VALUES
(1, 2, 2400.00, 'December 2026', 'Credit Card', 'Paid', '2026-12-01');

-- Seed Sample Maintenance Request
INSERT INTO maintenance_requests (property_id, tenant_id, title, description, priority, status) VALUES
(1, 2, 'HVAC Maintenance', 'Heating unit making a light rattling sound in the evening.', 'Medium', 'In Progress');
