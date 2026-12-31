CREATE DATABASE Seema;
USE Seema;

-- ==========================================
-- 1. TABLE CREATION & DATA INSERTION
-- ==========================================

-- Customers Table
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(50),
    City VARCHAR(30),
    JoinDate DATE
);

INSERT INTO Customers VALUES
(101,'Rahul Sharma','Bangalore','2023-01-15'),
(102,'Priya Mehta','Mumbai','2024-03-20'),
(103,'Arjun Nair','Chennai','2025-01-12'),
(104,'Sneha Gupta','Delhi','2022-07-10'),
(105,'Kavya Reddy','Hyderabad','2024-08-15'),
(106,'Amit Verma','Pune','2023-11-05'),
(107,'Rohan Singh','Kolkata','2024-05-18'),
(108,'Simran Kaur','Delhi','2025-02-01'),
(109,'Anjali Jain','Mumbai','2023-09-22'),
(110,'Vikram Patel','Ahmedabad','2022-12-30');

-- Orders Table
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT,
    OrderDate DATE,
    OrderAmount DECIMAL(10,2),
    Status VARCHAR(20),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

INSERT INTO Orders VALUES
(5001,101,'2025-01-05',12000,'Delivered'),
(5002,102,'2025-01-15',8500,'Pending'),
(5003,101,'2025-02-10',22000,'Delivered'),
(5004,104,'2025-02-15',4500,'Cancelled'),
(5005,103,'2025-03-01',17500,'Delivered'),
(5006,105,'2025-03-10',9800,'Pending'),
(5007,106,'2025-03-18',25000,'Delivered'),
(5008,107,'2025-04-02',14500,'Delivered'),
(5009,101,'2025-04-10',30000,'Delivered'),
(5010,109,'2025-04-15',6500,'Pending'),
(5011,110,'2025-05-01',42000,'Delivered'),
(5012,104,'2025-05-08',18000,'Delivered'),
(5013,106,'2025-05-15',7000,'Cancelled'),
(5014,102,'2025-05-20',27000,'Delivered'),
(5015,107,'2025-06-01',15500,'Pending');

-- Employees Table
CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    EmployeeName VARCHAR(50),
    ManagerID INT,
    Department VARCHAR(30),
    JoiningDate DATE,
    Salary DECIMAL(10,2),
    FOREIGN KEY (ManagerID) REFERENCES Employees(EmployeeID)
);

INSERT INTO Employees VALUES
(1,'Rajesh Kumar',NULL,'Management','2018-01-10',150000),
(2,'Neha Sharma',1,'Sales','2020-03-15',90000),
(3,'Amit Gupta',1,'IT','2019-06-20',110000),
(4,'Priyanka Singh',2,'Sales','2022-01-12',65000),
(5,'Vikas Patel',2,'Sales','2021-09-18',70000),
(6,'Rohit Jain',3,'IT','2023-02-05',60000),
(7,'Anjali Verma',3,'IT','2022-11-10',62000),
(8,'Karan Mehta',1,'HR','2021-05-25',80000),
(9,'Sneha Kapoor',8,'HR','2024-01-05',50000),
(10,'Arjun Malhotra',3,'IT','2024-04-15',55000);

-- ==========================================
-- 2. ASSIGNMENT QUERIES (ANSWERS 1 TO 12)
-- ==========================================

-- Answer 1
SELECT 
    c.CustomerName, 
    o.OrderID, 
    o.OrderAmount, 
    o.Status 
FROM Customers AS c 
INNER JOIN Orders AS o 
    ON c.CustomerID = o.CustomerID
ORDER BY o.OrderAmount DESC
LIMIT 5;

-- Answer 2
SELECT *
FROM Customers
WHERE CustomerName REGEXP '^[ARS]';

-- Answer 3
SELECT
    c.CustomerName,
    o.OrderID,
    o.OrderAmount,
    o.Status
FROM Customers AS c
INNER JOIN Orders AS o
    ON c.CustomerID = o.CustomerID
WHERE o.OrderAmount > 10000
  AND o.Status = 'Pending';

-- Answer 4
SELECT
    CustomerID,
    CustomerName,
    JoinDate,
    DATEDIFF(CURDATE(), JoinDate) AS DaysAssociated
FROM Customers
WHERE DATEDIFF(CURDATE(), JoinDate) > 365;

-- Answer 5
SELECT
    OrderID,
    OrderAmount AS Current_Amount,
    ROUND(OrderAmount * 0.18, 2) AS GST_18_Percent,
    ROUND(OrderAmount * 1.18, 2) AS Total_Amount_After_GST,
    DATE_ADD(OrderDate, INTERVAL 15 DAY) AS Expected_Collection_Date
FROM Orders;

-- Answer 6
SELECT
    c.CustomerName,
    o.OrderID,
    o.OrderAmount
FROM Customers AS c
INNER JOIN Orders AS o
    ON c.CustomerID = o.CustomerID
ORDER BY o.OrderAmount DESC
LIMIT 10 OFFSET 10;

-- Answer 7
SELECT
    c.CustomerID,
    c.CustomerName,
    c.JoinDate,
    DATEDIFF(CURDATE(), c.JoinDate) AS Days_Since_Registration
FROM Customers AS c
LEFT JOIN Orders AS o
    ON c.CustomerID = o.CustomerID
WHERE o.OrderID IS NULL;

-- Answer 8
SELECT
    e.EmployeeName,
    m.EmployeeName AS ManagerName,
    e.Department
FROM Employees AS e
LEFT JOIN Employees AS m
    ON e.ManagerID = m.EmployeeID;

-- Answer 9
SELECT
    c.CustomerName,
    c.JoinDate,
    MIN(o.OrderDate) AS OrderDate,
    DATEDIFF(MIN(o.OrderDate), c.JoinDate) AS Days_Taken_To_Place_First_Order
FROM Customers AS c
INNER JOIN Orders AS o
    ON c.CustomerID = o.CustomerID
GROUP BY
    c.CustomerID,
    c.CustomerName,
    c.JoinDate
HAVING
    DATEDIFF(MIN(o.OrderDate), c.JoinDate) BETWEEN 0 AND 30;

-- Answer 10
SELECT
    c.CustomerName,
    COALESCE(SUM(o.OrderAmount), 0) AS Total_Purchase_Amount,
    CASE
        WHEN COALESCE(SUM(o.OrderAmount), 0) > 50000 THEN 'Premium'
        WHEN COALESCE(SUM(o.OrderAmount), 0) >= 20000 THEN 'Gold'
        ELSE 'Silver'
    END AS Spending_Category,
    CASE
        WHEN c.JoinDate < '2024-01-01' THEN 'Loyal Customer'
        ELSE 'New Customer'
    END AS Loyalty_Status
FROM Customers AS c
LEFT JOIN Orders AS o
    ON c.CustomerID = o.CustomerID 
   AND o.Status = 'Delivered'
GROUP BY
    c.CustomerID,
    c.CustomerName,
    c.JoinDate;

-- Answer 11
SELECT
    c.CustomerName,
    o.OrderID,
    o.OrderAmount
FROM Customers AS c
INNER JOIN Orders AS o
    ON c.CustomerID = o.CustomerID
WHERE o.OrderAmount > (
    SELECT AVG(OrderAmount)
    FROM Orders
)
ORDER BY o.OrderAmount DESC;

-- Answer 12
SELECT
    c.CustomerName,
    o.OrderID,
    o.OrderAmount
FROM Customers AS c
INNER JOIN Orders AS o
    ON c.CustomerID = o.CustomerID
ORDER BY o.OrderAmount DESC
LIMIT 5 OFFSET 1;
