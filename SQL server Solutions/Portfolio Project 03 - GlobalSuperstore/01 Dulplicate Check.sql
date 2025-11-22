-- Checking for Duplicate Rows
-- Simple approach focusing on Order_ID + Product_ID combination
SELECT 
    'Duplicate_Analysis' AS Analysis,
    COUNT(*) AS Total_Duplicate_Sets,
    SUM(DuplicateCount) AS Total_Rows_In_Duplication,
    SUM(DuplicateCount - 1) AS Excess_Duplicate_Rows,
    (SELECT COUNT(*) FROM [Retail01_GlobalStore].[dbo].[Store]) AS Total_Table_Rows,
    CAST(SUM(DuplicateCount - 1) * 100.0 / 
         (SELECT COUNT(*) FROM [Retail01_GlobalStore].[dbo].[Store]) AS DECIMAL(5,2)) AS Duplicate_Percentage
FROM (
    SELECT 
        [Order_ID],
        [Product_ID],
        COUNT(*) AS DuplicateCount
    FROM [Retail01_GlobalStore].[dbo].[Store]
    GROUP BY [Order_ID], [Product_ID]
    HAVING COUNT(*) > 1
) AS DuplicateSummary;

-- View actual duplicate records with all details
WITH RankedDuplicates AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY 
                [Order_ID], [Order_Date], [Ship_Date], [Ship_Mode], [Customer_ID], [Customer_Name],
                [Segment], [City], [State], [Country], [Postal_Code], [Market], [Region],
                [Product_ID], [Category], [Sub_Category], [Product_Name], [Sales], [Quantity],
                [Discount], [Profit], [Shipping_Cost], [Order_Priority]
            ORDER BY Row_ID
        ) AS dup_sequence
    FROM [Retail01_GlobalStore].[dbo].[Store]
),
DuplicateGroups AS (
    SELECT 
        [Order_ID], [Product_ID], [Customer_ID], [Order_Date],
        COUNT(*) AS group_count
    FROM RankedDuplicates
    GROUP BY [Order_ID], [Product_ID], [Customer_ID], [Order_Date]
    HAVING COUNT(*) > 1
)
SELECT 
    rd.*,
    dg.group_count AS Duplicates_In_Group
FROM RankedDuplicates rd
JOIN DuplicateGroups dg ON rd.[Order_ID] = dg.[Order_ID] 
    AND rd.[Product_ID] = dg.[Product_ID]
    AND rd.[Customer_ID] = dg.[Customer_ID]
    AND rd.[Order_Date] = dg.[Order_Date]
WHERE rd.dup_sequence <= 2  -- Show first 2 rows from each duplicate group
ORDER BY rd.[Order_ID], rd.[Product_ID], rd.dup_sequence;