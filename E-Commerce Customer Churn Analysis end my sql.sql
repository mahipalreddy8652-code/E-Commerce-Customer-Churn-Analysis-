SELECT * FROM ecomm.customer_churn;

Data Cleaning:
Handling Missing Values and Outliers:
➢ Impute mean for the following columns, and round off to the nearest integer if required: 
WarehouseToHome, HourSpendOnApp, OrderAmountHikeFromlastYear, DaySinceLastOrder.

CREATE TABLE customer_churn_backup
AS
SELECT *
FROM ecomm.customer_churn;

SELECT
    SUM(WarehouseToHome IS NULL) AS WarehouseToHome_Null,
    SUM(HourSpendOnApp IS NULL) AS HourSpendOnApp_Null,
    SUM(OrderAmountHikeFromlastYear IS NULL) AS OrderAmountHike_Null,
    SUM(DaySinceLastOrder IS NULL) AS DaySinceLastOrder_Null,
    SUM(Tenure IS NULL) AS Tenure_Null,
    SUM(CouponUsed IS NULL) AS CouponUsed_Null,
    SUM(OrderCount IS NULL) AS OrderCount_Null
FROM ecomm.customer_churn;

SET SQL_SAFE_UPDATES = 0;

UPDATE ecomm.customer_churn
SET WarehouseToHome = 16
WHERE WarehouseToHome IS NULL;

SELECT COUNT(*)
FROM ecomm.customer_churn
WHERE WarehouseToHome IS NULL;

UPDATE ecomm.customer_churn
SET HourSpendOnApp = 3
WHERE HourSpendOnApp IS NULL;

UPDATE ecomm.customer_churn
SET OrderAmountHikeFromlastYear = 15
WHERE OrderAmountHikeFromlastYear IS NULL;

UPDATE ecomm.customer_churn
SET DaySinceLastOrder = 5
WHERE DaySinceLastOrder IS NULL;


➢ Impute mode for the following columns: Tenure, CouponUsed, OrderCount.

SELECT Tenure, COUNT(*) AS Frequency
FROM ecomm.customer_churn
WHERE Tenure IS NOT NULL
GROUP BY Tenure
ORDER BY Frequency DESC
LIMIT 1;

UPDATE ecomm.customer_churn
SET Tenure = 1
WHERE Tenure IS NULL;

SELECT CouponUsed, COUNT(*) AS Frequency
FROM ecomm.customer_churn
WHERE CouponUsed IS NOT NULL
GROUP BY CouponUsed
ORDER BY Frequency DESC
LIMIT 1;

UPDATE ecomm.customer_churn
SET CouponUsed = 205
WHERE CouponUsed IS NULL;

SELECT OrderCount, COUNT(*) AS Frequency
FROM ecomm.customer_churn
WHERE OrderCount IS NOT NULL
GROUP BY OrderCount
ORDER BY Frequency DESC
LIMIT 1;

UPDATE ecomm.customer_churn
SET OrderCount = 2
WHERE OrderCount IS NULL;

➢ Handle outliers in the 'WarehouseToHome' column by deleting rows where the values are greater than 100.

SELECT *
FROM ecomm.customer_churn
WHERE WarehouseToHome > 100;

DELETE FROM ecomm.customer_churn
WHERE WarehouseToHome > 100;

SELECT COUNT(*)
FROM ecomm.customer_churn
WHERE WarehouseToHome > 100;

SELECT
SUM(WarehouseToHome IS NULL) AS Warehouse_Null,
SUM(HourSpendOnApp IS NULL) AS Hours_Null,
SUM(OrderAmountHikeFromlastYear IS NULL) AS Hike_Null,
SUM(DaySinceLastOrder IS NULL) AS Days_Null,
SUM(Tenure IS NULL) AS Tenure_Null,
SUM(CouponUsed IS NULL) AS Coupon_Null,
SUM(OrderCount IS NULL) AS Order_Null
FROM ecomm.customer_churn;

Dealing with Inconsistencies:
➢ Replace occurrences of “Phone” in the 'PreferredLoginDevice' column and “Mobile” in 
the 'PreferedOrderCat' column with “Mobile Phone” to ensure uniformity.

UPDATE ecomm.customer_churn
SET PreferredLoginDevice = 'Mobile Phone'
WHERE PreferredLoginDevice = 'Phone';

UPDATE ecomm.customer_churn
SET PreferedOrderCat = 'Mobile Phone'
WHERE PreferedOrderCat = 'Mobile';

➢ Standardize payment mode values: Replace "COD" with "Cash on Delivery" 
and "CC" with "Credit Card" in the PreferredPaymentMode column.

UPDATE ecomm.customer_churn
SET PreferredPaymentMode = 'Cash on Delivery'
WHERE PreferredPaymentMode = 'COD';

UPDATE ecomm.customer_churn
SET PreferredPaymentMode = 'Credit Card'
WHERE PreferredPaymentMode = 'CC';

SELECT DISTINCT PreferredPaymentMode
FROM ecomm.customer_churn;


Data Transformation

Column Renaming:
➢ Rename the column "PreferedOrderCat" to "PreferredOrderCat".

ALTER TABLE ecomm.customer_churn
RENAME COLUMN PreferedOrderCat TO PreferredOrderCat;

➢ Rename the column "HourSpendOnApp" to "HoursSpentOnApp".

ALTER TABLE ecomm.customer_churn
RENAME COLUMN HourSpendOnApp TO HoursSpentOnApp;

DESC ecomm.customer_churn;

Creating New Columns:
➢ Create a new column named ‘ComplaintReceived’ with values "Yes" 
if the corresponding value in the ‘Complain’ is 1, and "No" otherwise.

ALTER TABLE ecomm.customer_churn
ADD COLUMN ComplaintReceived VARCHAR(3);

UPDATE ecomm.customer_churn
SET ComplaintReceived = CASE
    WHEN Complain = 1 THEN 'Yes'
    ELSE 'No'
END;

SELECT Complain, ComplaintReceived
FROM ecomm.customer_churn;

➢ Create a new column named 'ChurnStatus'. Set its value to “Churned” if the 
corresponding value in the 'Churn' column is 1, else assign “Active”.

ALTER TABLE ecomm.customer_churn
ADD COLUMN ChurnStatus VARCHAR(10);

UPDATE ecomm.customer_churn
SET ChurnStatus = CASE
    WHEN Churn = 1 THEN 'Churned'
    ELSE 'Active'
END;

SELECT Churn, ChurnStatus
FROM ecomm.customer_churn;


Column Dropping:
➢ Drop the columns "Churn" and "Complain" from the table.

SELECT DISTINCT Churn, ChurnStatus
FROM ecomm.customer_churn;

SELECT DISTINCT Complain, ComplaintReceived
FROM ecomm.customer_churn;

ALTER TABLE ecomm.customer_churn
DROP COLUMN Churn,
DROP COLUMN Complain;

DESC ecomm.customer_churn;

Data Exploration and Analysis:

➢ Retrieve the count of churned and active customers from the dataset.

SELECT ChurnStatus, COUNT(*) AS CustomerCount
FROM ecomm.customer_churn
GROUP BY ChurnStatus;

➢ Display the average tenure and total cashback amount of customers who churned.

SELECT
    ROUND(AVG(Tenure), 2) AS AverageTenure,
    SUM(CashbackAmount) AS TotalCashbackAmount
FROM ecomm.customer_churn
WHERE ChurnStatus = 'Churned';

➢ Determine the percentage of churned customers who complained.

SELECT
    ROUND(
        SUM(CASE WHEN ComplaintReceived = 'Yes'
        THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2
    ) AS ComplaintPercentage
FROM ecomm.customer_churn
WHERE ChurnStatus = 'Churned';

➢ Identify the city tier with the highest number of churned 
customers whose preferred order category is Laptop & Accessory.

SELECT CityTier, COUNT(*) AS CustomerCount
FROM ecomm.customer_churn
WHERE ChurnStatus = 'Churned'
AND PreferredOrderCat = 'Laptop & Accessory'
GROUP BY CityTier
ORDER BY CustomerCount DESC
LIMIT 1;

➢ Identify the most preferred payment mode among active customers. 

SELECT PreferredPaymentMode,
       COUNT(*) AS CustomerCount
FROM ecomm.customer_churn
WHERE ChurnStatus = 'Active'
GROUP BY PreferredPaymentMode
ORDER BY CustomerCount DESC
LIMIT 1;

➢ Calculate the total order amount hike from last year for customers who are single 
and prefer mobile phones for ordering.

SELECT SUM(OrderAmountHikeFromlastYear) AS TotalOrderAmountHike
FROM ecomm.customer_churn
WHERE MaritalStatus = 'Single'
AND PreferredOrderCat = 'Mobile Phone';

➢ Find the average number of devices registered among customers who used UPI as 
their preferred payment mode. 

SELECT ROUND(AVG(NumberOfDeviceRegistered), 2) AS AverageDevices
FROM ecomm.customer_churn
WHERE PreferredPaymentMode = 'UPI';

➢ Determine the city tier with the highest number of customers. 

SELECT CityTier, COUNT(*) AS CustomerCount
FROM ecomm.customer_churn
GROUP BY CityTier
ORDER BY CustomerCount DESC
LIMIT 1;

➢ Identify the gender that utilized the highest number of coupons.

SELECT Gender, SUM(CouponUsed) AS TotalCoupons
FROM ecomm.customer_churn
GROUP BY Gender
ORDER BY TotalCoupons DESC
LIMIT 1;

➢ List the number of customers and the maximum hours spent on the app in each 
preferred order category. 

SELECT PreferredOrderCat,
       COUNT(*) AS CustomerCount,
       MAX(HoursSpentOnApp) AS MaxHours
FROM ecomm.customer_churn
GROUP BY PreferredOrderCat;

➢ Calculate the total order count for customers who prefer using credit cards and 
have the maximum satisfaction score.

SELECT SUM(OrderCount) AS TotalOrderCount
FROM ecomm.customer_churn
WHERE PreferredPaymentMode = 'Credit Card'
AND SatisfactionScore = (
    SELECT MAX(SatisfactionScore)
    FROM ecomm.customer_churn
);


➢ What is the average satisfaction score of customers who have complained?

SELECT ROUND(AVG(SatisfactionScore), 2) AS AverageSatisfaction
FROM ecomm.customer_churn
WHERE ComplaintReceived = 'Yes';


➢ List the preferred order category among customers who used more than 5 
coupons. 

SELECT DISTINCT PreferredOrderCat
FROM ecomm.customer_churn
WHERE CouponUsed > 5;


➢ List the top 3 preferred order categories with the highest average cashback 
amount. 

SELECT PreferredOrderCat,
       ROUND(AVG(CashbackAmount), 2) AS AverageCashback
FROM ecomm.customer_churn
GROUP BY PreferredOrderCat
ORDER BY AverageCashback DESC
LIMIT 3;

➢ Find the preferred payment modes of customers whose average tenure is 10 
months and have placed more than 500 orders. 

SELECT PreferredPaymentMode,
       ROUND(AVG(Tenure), 2) AS AverageTenure,
       SUM(OrderCount) AS TotalOrders
FROM ecomm.customer_churn
GROUP BY PreferredPaymentMode
HAVING AVG(Tenure) = 10
AND SUM(OrderCount) > 500;

➢ Categorize customers based on their distance from the warehouse to home such 
as 'Very Close Distance' for distances <=5km, 'Close Distance' for <=10km, 
'Moderate Distance' for <=15km, and 'Far Distance' for >15km. Then, display the 
churn status breakdown for each distance category.

SELECT
    CASE
        WHEN WarehouseToHome <= 5 THEN 'Very Close Distance'
        WHEN WarehouseToHome <= 10 THEN 'Close Distance'
        WHEN WarehouseToHome <= 15 THEN 'Moderate Distance'
        ELSE 'Far Distance'
    END AS DistanceCategory,
    ChurnStatus,
    COUNT(*) AS CustomerCount
FROM ecomm.customer_churn
GROUP BY DistanceCategory, ChurnStatus;


➢ List the customer’s order details who are married, live in City Tier-1, and their 
order counts are more than the average number of orders placed by all 
customers. 

SELECT CustomerID, MaritalStatus, CityTier, OrderCount
FROM ecomm.customer_churn
WHERE MaritalStatus = 'Married'
AND CityTier = 1
AND OrderCount > (
    SELECT AVG(OrderCount)
    FROM ecomm.customer_churn
);

➢ a) Create a ‘customer_returns’ table in the ‘ecomm’ database and insert the 
following data: 

CREATE TABLE ecomm.customer_returns (
    ReturnID INT PRIMARY KEY,
    CustomerID INT,
    ReturnDate DATE,
    RefundAmount DECIMAL(10,2)
);

INSERT INTO ecomm.customer_returns
(ReturnID, CustomerID, ReturnDate, RefundAmount)
VALUES
(1001, 50022, '2023-01-01', 2130),
(1002, 50316, '2023-01-23', 2000),
(1003, 51099, '2023-02-14', 2290),
(1004, 52321, '2023-03-08', 2510),
(1005, 52928, '2023-03-20', 3000),
(1006, 53749, '2023-04-17', 1740),
(1007, 54206, '2023-04-21', 3250),
(1008, 54838, '2023-04-30', 1990);

SELECT * FROM ecomm.customer_returns;

b) Display the return details along with the customer details of those who have 
churned and have made complaints.

SELECT c.*, r.ReturnID, r.ReturnDate, r.RefundAmount
FROM ecomm.customer_churn AS c
INNER JOIN ecomm.customer_returns AS r
ON c.CustomerID = r.CustomerID
WHERE c.ChurnStatus = 'Churned'
AND c.ComplaintReceived = 'Yes';












