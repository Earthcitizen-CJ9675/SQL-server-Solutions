-- Frequency ANalysis
-- 1. Ship_Mode Analysis
SELECT 
    Ship_Mode AS 'Ship_Mode',
    COUNT(*) AS 'Total Count',
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Retail01_GlobalStore].[dbo].[Store]) AS DECIMAL(5,2)) AS 'Percentage'
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Ship_Mode
ORDER BY COUNT(*) DESC;

-- 2. Segment Analysis
SELECT 
    Segment AS 'Segment',
    COUNT(*) AS 'Total Count',
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Retail01_GlobalStore].[dbo].[Store]) AS DECIMAL(5,2)) AS 'Percentage'
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Segment
ORDER BY COUNT(*) DESC;

-- 3. Market Analysis
SELECT 
    Market AS 'Market',
    COUNT(*) AS 'Total Count',
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Retail01_GlobalStore].[dbo].[Store]) AS DECIMAL(5,2)) AS 'Percentage'
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Market
ORDER BY COUNT(*) DESC;

-- 4. Category Analysis
SELECT 
    Category AS 'Category',
    COUNT(*) AS 'Total Count',
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Retail01_GlobalStore].[dbo].[Store]) AS DECIMAL(5,2)) AS 'Percentage'
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Category
ORDER BY COUNT(*) DESC;

-- 5. Sub_Category Analysis
SELECT 
    Sub_Category AS 'Sub_Category',
    COUNT(*) AS 'Total Count',
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Retail01_GlobalStore].[dbo].[Store]) AS DECIMAL(5,2)) AS 'Percentage'
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Sub_Category
ORDER BY COUNT(*) DESC;

-- 6. Order_Priority Analysis
SELECT 
    Order_Priority AS 'Order_Priority',
    COUNT(*) AS 'Total Count',
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Retail01_GlobalStore].[dbo].[Store]) AS DECIMAL(5,2)) AS 'Percentage'
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Order_Priority
ORDER BY COUNT(*) DESC;

-- Combined view of all categorical columns (optional)
SELECT 'Ship_Mode' AS Column_Name, Ship_Mode AS Value, COUNT(*) AS Count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Retail01_GlobalStore].[dbo].[Store]) AS DECIMAL(5,2)) AS Percentage
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Ship_Mode
UNION ALL
SELECT 'Segment' AS Column_Name, Segment AS Value, COUNT(*) AS Count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Retail01_GlobalStore].[dbo].[Store]) AS DECIMAL(5,2)) AS Percentage
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Segment
UNION ALL
SELECT 'Market' AS Column_Name, Market AS Value, COUNT(*) AS Count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Retail01_GlobalStore].[dbo].[Store]) AS DECIMAL(5,2)) AS Percentage
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Market
UNION ALL
SELECT 'Category' AS Column_Name, Category AS Value, COUNT(*) AS Count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Retail01_GlobalStore].[dbo].[Store]) AS DECIMAL(5,2)) AS Percentage
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Category
UNION ALL
SELECT 'Sub_Category' AS Column_Name, Sub_Category AS Value, COUNT(*) AS Count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Retail01_GlobalStore].[dbo].[Store]) AS DECIMAL(5,2)) AS Percentage
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Sub_Category
UNION ALL
SELECT 'Order_Priority' AS Column_Name, Order_Priority AS Value, COUNT(*) AS Count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Retail01_GlobalStore].[dbo].[Store]) AS DECIMAL(5,2)) AS Percentage
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Order_Priority
ORDER BY Column_Name, Count DESC;







-- 1. Relationship Analysis with Numerical Variables

-- Average Metrics by Category
-- Average Sales, Profit, Quantity by Category
SELECT 
    Category,
    COUNT(*) AS Count,
    round(AVG(Sales), 0) AS Avg_Sales,
    round(AVG(Profit), 0) AS Avg_Profit,
    round(AVG(Quantity), 0) AS Avg_Quantity,
    round(AVG(Discount), 2) AS Avg_Discount
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Category
ORDER BY Avg_Profit DESC;

-- Performance by Ship_Mode
SELECT 
    Ship_Mode,
    AVG(Sales) AS Avg_Sales,
    AVG(Profit) AS Avg_Profit,
    AVG(DATEDIFF(day, Order_Date, Ship_Date)) AS Avg_Shipping_Days
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Ship_Mode
ORDER BY Avg_Shipping_Days;

-- 2. Cross-Tabulation & Association Analysis

-- Category vs Segment Analysis
-- Category performance across different customer segments
SELECT 
    Category,
    Segment,
    COUNT(*) AS Transaction_Count,
    round(SUM(Sales), 0) AS Total_Sales,
    round(SUM(Profit), 0) AS Total_Profit,
    round(AVG(Profit), 0) AS Avg_Profit
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Category, Segment
ORDER BY Category, Total_Profit DESC;

-- Market vs Sub_Category Analysis
-- Market performance by product Sub_Category
SELECT 
    Market,
    Sub_Category,
    COUNT(*) AS Order_Count,
    round(SUM(Sales), 0) AS Total_Sales,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY Market) AS DECIMAL(5,2)) AS Market_Share_Percent
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Market, Sub_Category
ORDER BY Market, Total_Sales DESC;

-- 3. Temporal Analysis

-- Seasonal Patterns by Sub_Category
-- Monthly performance by Sub_Category
SELECT 
    Sub_Category,
    DATEPART(MONTH, Order_Date) AS Order_Month,
    COUNT(*) AS Order_Count,
    round(SUM(Sales),0) AS Total_Sales,
    round(AVG(Sales), 0) AS Avg_Sales
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Sub_Category, DATEPART(MONTH, Order_Date)
ORDER BY Sub_Category, Order_Month;

-- Day of week patterns by segment
SELECT 
    Segment,
    DATENAME(WEEKDAY, Order_Date) AS Order_Day,
    COUNT(*) AS Order_Count,
    AVG(Sales) AS Avg_Sales
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Segment, DATENAME(WEEKDAY, Order_Date)
ORDER BY Segment, Order_Count DESC;

-- 4. Profitability & Performance Analysis

-- Profit Margins by Category
-- Profitability analysis
SELECT 
    Category,
    Sub_Category,
    COUNT(*) AS Order_Count,
    round(SUM(Sales), 0) AS Total_Sales,
    round(SUM(Profit), 0) AS Total_Profit,
    CAST(SUM(Profit) * 100.0 / SUM(Sales) AS DECIMAL(5,2)) AS Profit_Margin_Percent,
    SUM(CASE WHEN Profit < 0 THEN 1 ELSE 0 END) AS Loss_Making_Orders,
    CAST(SUM(CASE WHEN Profit < 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS Loss_Percentage
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Category, Sub_Category
ORDER BY Profit_Margin_Percent DESC;

-- Discount Impact Analysis
-- Discount effectiveness by category
SELECT 
    Sub_Category,
    CASE 
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount <= 0.1 THEN 'Low Discount (1-10%)'
        WHEN Discount <= 0.2 THEN 'Medium Discount (11-20%)'
        ELSE 'High Discount (>20%)'
    END AS Discount_Range,
    COUNT(*) AS Order_Count,
    round(AVG(Sales), 0) AS Avg_Sales,
    round(AVG(Profit), 0) AS Avg_Profit,
    CAST(SUM(Profit) * 100.0 / SUM(Sales) AS DECIMAL(5,2)) AS Profit_Margin
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Sub_Category, 
    CASE 
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount <= 0.1 THEN 'Low Discount (1-10%)'
        WHEN Discount <= 0.2 THEN 'Medium Discount (11-20%)'
        ELSE 'High Discount (>20%)'
    END
ORDER BY Sub_Category, Discount_Range;

-- 5. Customer Behavior Analysis

-- Customer Segmentation Patterns
-- Customer value by segment
SELECT 
    Segment,
    COUNT(DISTINCT Customer_ID) AS Unique_Customers,
    COUNT(*) AS Total_Orders,
    round(AVG(Sales), 0) AS Avg_Order_Value,
    round(SUM(Sales) / COUNT(DISTINCT Customer_ID), 0) AS Avg_Customer_Value
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Segment
ORDER BY Avg_Customer_Value DESC;

-- Repeat customer analysis by category
SELECT 
    Sub_Category,
    COUNT(DISTINCT Customer_ID) AS Total_Customers,
    SUM(CASE WHEN Order_Count > 1 THEN 1 ELSE 0 END) AS Repeat_Customers,
    CAST(SUM(CASE WHEN Order_Count > 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(DISTINCT Customer_ID) AS DECIMAL(5,2)) AS Repeat_Customer_Rate
FROM (
    SELECT 
        Sub_Category,
        Customer_ID,
        COUNT(*) AS Order_Count
    FROM [Retail01_GlobalStore].[dbo].[Store]
    GROUP BY Sub_Category, Customer_ID
) AS CustomerOrders
GROUP BY Sub_Category
ORDER BY Repeat_Customer_Rate DESC;

-- 6. Geographic Analysis

-- Market Performance
-- Market analysis by Sub_Category
SELECT 
    Market,
    Sub_Category,
    COUNT(*) AS Order_Count,
    round(SUM(Sales), 0) AS Total_Sales,
    round(AVG(Profit), 0) AS Avg_Profit,
    CAST(SUM(Sales) * 100.0 / SUM(SUM(Sales)) OVER (PARTITION BY Market) AS DECIMAL(5,2)) AS Category_Share_Percent
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Market, Sub_Category
ORDER BY Market, Total_Sales DESC;

-- City-level category preferences
SELECT 
    City,
    Category,
    COUNT(*) AS Order_Count,
    RANK() OVER (PARTITION BY City ORDER BY COUNT(*) DESC) AS Category_Rank
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY City, Category
HAVING COUNT(*) >= 10  -- Only cities with significant orders
ORDER BY City, Order_Count DESC;

-- 7. Operational Efficiency Analysis

-- Shipping Performance
-- Shipping efficiency by mode and Sub_Category
SELECT 
    Ship_Mode,
    Sub_Category,
    AVG(DATEDIFF(day, Order_Date, Ship_Date)) AS Avg_Processing_Days,
    round(AVG(Shipping_Cost), 0) AS Avg_Shipping_Cost,
    CAST(SUM(CASE WHEN DATEDIFF(day, Order_Date, Ship_Date) > 7 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS Late_Shipment_Percent
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Ship_Mode, Sub_Category
ORDER BY Ship_Mode, Avg_Processing_Days;

-- Order priority effectiveness
SELECT 
    Order_Priority,
    AVG(DATEDIFF(day, Order_Date, Ship_Date)) AS Actual_Processing_Days,
    CASE 
        WHEN Order_Priority = 'Critical' THEN 1
        WHEN Order_Priority = 'High' THEN 3
        WHEN Order_Priority = 'Medium' THEN 5
        WHEN Order_Priority = 'Low' THEN 7
    END AS Expected_Processing_Days,
    CAST(AVG(Profit) AS DECIMAL(10,2)) AS Avg_Profit
FROM [Retail01_GlobalStore].[dbo].[Store]
GROUP BY Order_Priority
ORDER BY Order_Priority;

-- 8. Product Portfolio Analysis

-- Sub-Category Performance
-- ABC analysis of sub-categories
WITH SubCategoryStats AS (
    SELECT 
        Sub_Category,
        COUNT(*) AS Order_Count,
        round(SUM(Sales), 0) AS Total_Sales,
        round(SUM(Profit), 0) AS Total_Profit,
        CAST(SUM(Sales) * 100.0 / (SELECT SUM(Sales) FROM [Retail01_GlobalStore].[dbo].[Store]) AS DECIMAL(5,2)) AS Sales_Contribution_Percent
    FROM [Retail01_GlobalStore].[dbo].[Store]
    GROUP BY Sub_Category
)
SELECT 
    Sub_Category,
    Order_Count,
    Total_Sales,
    Total_Profit,
    Sales_Contribution_Percent,
    CASE 
        WHEN Sales_Contribution_Percent >= 10 THEN 'A - High Value'
        WHEN Sales_Contribution_Percent >= 5 THEN 'B - Medium Value'
        ELSE 'C - Low Value'
    END AS ABC_Classification
FROM SubCategoryStats
ORDER BY Total_Sales DESC;