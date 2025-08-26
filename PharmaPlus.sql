CREATE DATABASE PharmaPlusDB;
GO

USE PharmaPlusDB;
GO

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY IDENTITY(1,1),
    CustomerName VARCHAR(100) NOT NULL,
    Phone VARCHAR(15),
    Address VARCHAR(100)
);

CREATE TABLE Suppliers (
    SupplierID INT PRIMARY KEY IDENTITY(1,1),
    SupplierName VARCHAR(100) NOT NULL,
    CompanyName VARCHAR(100) NOT NULL,
    Contact VARCHAR(15)
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY IDENTITY(1,1),
    ProductName NVARCHAR(100) NOT NULL,
    SupplierID INT,
    Price DECIMAL(10,2),
    Quantity INT,
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Inventory (
    InventoryID INT PRIMARY KEY IDENTITY(1,1),
    ProductID INT NOT NULL,
    StockIn INT DEFAULT 0,
    StockOut INT DEFAULT 0,
    CurrentStock AS (StockIn - StockOut),
    LastUpdated DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Invoices (
    InvoiceID INT PRIMARY KEY IDENTITY(1,1),
    CustomerID INT,
    InvoiceDate DATE DEFAULT GETDATE(),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE InvoiceDetails (
    InvoiceDetailID INT PRIMARY KEY IDENTITY(1,1),
    InvoiceID INT,
    ProductID INT,
    Quantity INT,
    TotalAmount DECIMAL(10,2),
    FOREIGN KEY (InvoiceID) REFERENCES Invoices(InvoiceID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Insert data into Suppliers
INSERT INTO Suppliers (SupplierName, CompanyName, Contact) 
VALUES 
    ('Ali Ahmed', 'Getz Pharma', '03001234567'),
    ('Fatima Khan', 'Hilton Pharma', '03111234568'),
    ('Usman Malik', 'Searle Pakistan', '03211234569'),
    ('Zahra Riaz', 'Samson''s Pharmaceuticals', '03331234570'),
    ('Bilal Akhtar', 'Abbott Pakistan', '03451234571');

	SELECT * FROM Suppliers

-- Insert data into Products
INSERT INTO Products (ProductName, SupplierID, Price, Quantity) 
VALUES 
    ('Panadol 500mg (Strip of 10)', 1, 25.50, 100),
    ('Brufen 400mg (Strip of 10)', 2, 35.75, 80),
    ('Flagyl 400mg (Strip of 10)', 3, 50.00, 60),
    ('Augmentin 625mg (10 tablets)', 4, 220.00, 45),
    ('Livogen Syrup 200ml', 5, 180.25, 70),
    ('Risek 40mg (7 capsules)', 2, 450.00, 30),
    ('Disprin Tablets (10 tablets)', 1, 12.00, 120);

	SELECT * FROM Products

-- Insert data into Customers
INSERT INTO Customers (CustomerName, Phone, Address) 
VALUES 
    ('Ahmed Farooq', '03009876543', 'House 10, Clifton, Karachi'),
    ('Sadia Iqbal', '03129876544', 'Flat 5, Gulberg, Lahore'),
    ('Kamran Ali', '03229876545', 'Shop 23, Saddar, Rawalpindi'),
    ('Ayesha Aslam', '03349876546', 'Street 7, Nazimabad, Karachi'),
    ('Javed Khan', '03469876547', 'Plot 14, PECHS, Lahore');

	SELECT * FROM Customers

-- Insert data into Inventory
INSERT INTO Inventory (ProductID, StockIn, StockOut) 
VALUES 
    (1, 200, 100),  -- Panadol
    (2, 150, 30),  -- Brufen
    (3, 100, 10),  -- Flagyl
    (4, 80, 0),   -- Augmentin
    (5, 100, 0),  -- Livogen
    (6, 50, 20),   -- Risek
    (7, 200, 120);  -- Disprin

	SELECT * FROM Inventory

-- Insert data into Invoices
INSERT INTO Invoices (CustomerID, InvoiceDate) 
VALUES 
    (1, '2024-07-01'),  -- Invoice for Ahmed Farooq
    (2, '2024-07-05'),  -- Invoice for Sadia Iqbal
    (3, '2024-07-10');  -- Invoice for Kamran Ali

	SELECT * FROM Invoices

-- Insert data into InvoiceDetails
INSERT INTO InvoiceDetails (InvoiceID, ProductID, Quantity, TotalAmount) 
VALUES 
    (1, 1, 3, 76.50),  -- Invoice 1: Ahmed bought 3 Panadol
    (1, 2, 1, 35.75),  -- Invoice 1: Ahmed bought 1 Brufen
    (2, 4, 2, 440.00), -- Invoice 2: Sadia bought 2 Augmentin
    (2, 3, 1, 50.00);  -- Invoice 2: Sadia bought 1 Flagyl

	SELECT * FROM InvoiceDetails

-- Get all customers from Lahore
SELECT * FROM Customers 
WHERE Address LIKE '%Lahore%';

-- List products with price less than 100 PKR
SELECT ProductName, Price 
FROM Products 
WHERE Price < 100;

-- Show inventory with less than 50 items
SELECT p.ProductName, i.CurrentStock
FROM Products p
JOIN Inventory i ON p.ProductID = i.ProductID
WHERE i.CurrentStock < 50;

-- Update product price (increase Panadol price by 10%)
UPDATE Products
SET Price = Price * 1.10
WHERE ProductName = 'Panadol 500mg (Strip of 10)';

-- Correct customer address
UPDATE Customers
SET Address = 'Flat 8, DHA Phase 5, Lahore'
WHERE CustomerID = 2;

-- Delete a product that's discontinued
DELETE FROM Products
WHERE ProductName = 'Disprin Tablets (10 tablets)';

-- Remove a customer 
DELETE FROM Customers
WHERE CustomerID = 3;

-- Show all invoices with customer details
SELECT i.InvoiceID, c.CustomerName, i.InvoiceDate
FROM Invoices i
JOIN Customers c ON i.CustomerID = c.CustomerID;

-- List products with supplier info
SELECT p.ProductName, s.SupplierName, s.Contact
FROM Products p
JOIN Suppliers s ON p.SupplierID = s.SupplierID;

-- Create view for daily sales report
CREATE VIEW DailySales AS
SELECT 
    i.InvoiceDate,
    c.CustomerName,
    COUNT(id.InvoiceDetailID) AS ItemsPurchased,
    SUM(id.TotalAmount) AS TotalSale
FROM Invoices i
JOIN Customers c ON i.CustomerID = c.CustomerID
JOIN InvoiceDetails id ON i.InvoiceID = id.InvoiceID
GROUP BY i.InvoiceDate, c.CustomerName;

-- Create view for low stock alert
CREATE VIEW LowStockAlert AS
SELECT 
    p.ProductName,
    i.CurrentStock,
    s.SupplierName,
    s.Contact
FROM Products p
JOIN Inventory i ON p.ProductID = i.ProductID
JOIN Suppliers s ON p.SupplierID = s.SupplierID
WHERE i.CurrentStock < 20;

-- Find customers who haven't purchased anything
SELECT c.CustomerName, c.Phone
FROM Customers c
LEFT JOIN Invoices i ON c.CustomerID = i.CustomerID
WHERE i.InvoiceID IS NULL;

-- Top 3 best-selling products
SELECT TOP 3
    p.ProductName,
    SUM(id.Quantity) AS TotalSold,
    SUM(id.TotalAmount) AS TotalRevenue
FROM Products p
JOIN InvoiceDetails id ON p.ProductID = id.ProductID
GROUP BY p.ProductName
ORDER BY TotalSold DESC;