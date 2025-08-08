CREATE DATABASE EcommerceDB;
USE EcommerceDB;

-- Customers table
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerName VARCHAR(100),
    Email VARCHAR(100),
    City VARCHAR(50)
);

-- Products table
CREATE TABLE Products (
    ProductID INT PRIMARY KEY AUTO_INCREMENT,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2),
    Stock INT
);

-- Orders table
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT,
    OrderDate DATE,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- OrderDetails table
CREATE TABLE OrderDetails (
    OrderDetailID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT,
    ProductID INT,
    Quantity INT,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);




INSERT INTO Customers (CustomerName, Email, City) VALUES
('Alice Johnson', 'alice@example.com', 'Delhi'),
('Bob Smith', 'bob@example.com', 'Mumbai'),
('Charlie Lee', 'charlie@example.com', 'Bangalore');

-- Products
INSERT INTO Products (ProductName, Category, Price, Stock) VALUES
('Laptop', 'Electronics', 55000.00, 10),
('Phone', 'Electronics', 30000.00, 15),
('Shoes', 'Fashion', 2500.00, 50),
('Watch', 'Fashion', 5000.00, 20);

-- Orders
INSERT INTO Orders (CustomerID, OrderDate) VALUES
(1, '2025-08-01'),
(2, '2025-08-02'),
(3, '2025-08-03');

-- Order Details
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES
(1, 1, 1), -- Alice buys Laptop
(1, 3, 2), -- Alice buys Shoes
(2, 2, 1), -- Bob buys Phone
(3, 4, 1); -- Charlie buys Watch

-- SELECT, WHERE, ORDER BY, GROUP BY

-- Select products with price > 5000
SELECT ProductName, Price
FROM Products
WHERE Price > 5000
ORDER BY Price DESC;

-- Total quantity sold per product
SELECT p.ProductName, SUM(od.Quantity) AS TotalSold
FROM OrderDetails od
JOIN Products p ON od.ProductID = p.ProductID
GROUP BY p.ProductName
ORDER BY TotalSold DESC;

-- JOINS (INNER, LEFT, RIGHT)

-- INNER JOIN: Orders with customer names
SELECT o.OrderID, c.CustomerName, o.OrderDate
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID;

-- LEFT JOIN: Show all customers and their orders (including those without orders)
SELECT c.CustomerName, o.OrderID
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID;

-- RIGHT JOIN: Show all orders and their customers (right join example)
SELECT c.CustomerName, o.OrderID
FROM Customers c
RIGHT JOIN Orders o ON c.CustomerID = o.CustomerID;
-- Subqueries

-- Products priced above the average price
SELECT ProductName, Price
FROM Products
WHERE Price > (SELECT AVG(Price) FROM Products);

-- Customers who have placed more than 1 order
SELECT CustomerName
FROM Customers
WHERE CustomerID IN (
    SELECT CustomerID
    FROM Orders
    GROUP BY CustomerID
    HAVING COUNT(OrderID) > 1
);
-- Aggregate Functions (SUM, AVG)

-- Total revenue from all orders
SELECT SUM(p.Price * od.Quantity) AS TotalRevenue
FROM OrderDetails od
JOIN Products p ON od.ProductID = p.ProductID;

-- Average order value
SELECT AVG(OrderTotal) AS AvgOrderValue
FROM (
    SELECT o.OrderID, SUM(p.Price * od.Quantity) AS OrderTotal
    FROM Orders o
    JOIN OrderDetails od ON o.OrderID = od.OrderID
    JOIN Products p ON od.ProductID = p.ProductID
    GROUP BY o.OrderID
) AS OrderSums;
-- Create Views for Analysis

-- View: Sales summary per customer
CREATE VIEW CustomerSales AS
SELECT c.CustomerName, SUM(p.Price * od.Quantity) AS TotalSpent
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
GROUP BY c.CustomerName;

-- View: Product performance
CREATE VIEW ProductPerformance AS
SELECT p.ProductName, SUM(od.Quantity) AS TotalSold, SUM(p.Price * od.Quantity) AS Revenue
FROM Products p
JOIN OrderDetails od ON p.ProductID = od.ProductID
GROUP BY p.ProductName;

-- Optimize Queries withIndexe

-- Create indexes for faster lookups
CREATE INDEX idx_customer_city ON Customers(City);
CREATE INDEX idx_product_category ON Products(Category);
CREATE INDEX idx_orders_customerid ON Orders(CustomerID);
CREATE INDEX idx_orderdetails_productid ON OrderDetails(ProductID);