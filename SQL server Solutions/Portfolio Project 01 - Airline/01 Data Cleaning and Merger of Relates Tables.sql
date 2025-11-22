-- Check for non-numeric values in International_Miles.Miles
SELECT Miles 
FROM dbo.International_Miles 
WHERE TRY_CAST(Miles AS FLOAT) IS NULL 
AND Miles IS NOT NULL;

-- Check for non-integer values in Total_Operating_Fleet.Total_Operating_Fleet
SELECT [Total_Operating_Fleet] 
FROM dbo.Total_Operating_Fleet 
WHERE TRY_CAST([Total_Operating_Fleet] AS INT) IS NULL 
AND [Total_Operating_Fleet] IS NOT NULL;

-- Preview the Conversion
-- Test the conversion logic for International_Miles
SELECT 
    Miles as Original,
    REPLACE(Miles, ',', '') as WithoutCommas,
    CASE 
        WHEN Miles = '-' THEN NULL
        WHEN TRY_CAST(REPLACE(Miles, ',', '') AS FLOAT) IS NOT NULL THEN 'VALID'
        ELSE 'INVALID'
    END as ConversionCheck
FROM dbo.International_Miles 
WHERE Miles IS NOT NULL
ORDER BY ConversionCheck;

-- Test the conversion logic for Total_Operating_Fleet
SELECT 
    Total_Operating_Fleet as Original,
    CASE 
        WHEN Total_Operating_Fleet = '-' THEN NULL
        WHEN TRY_CAST(Total_Operating_Fleet AS INT) IS NOT NULL THEN 'VALID'
        ELSE 'INVALID'
    END as ConversionCheck
FROM dbo.Total_Operating_Fleet 
WHERE Total_Operating_Fleet IS NOT NULL
ORDER BY ConversionCheck;

-- Convert to proper Data Type
-- First, remove commas from International_Miles.Miles and handle hyphens
UPDATE dbo.International_Miles 
SET Miles = NULL 
WHERE Miles = '-' OR TRY_CAST(REPLACE(Miles, ',', '') AS FLOAT) IS NULL;

-- For rows with commas, remove the commas
UPDATE dbo.International_Miles 
SET Miles = REPLACE(Miles, ',', '')
WHERE Miles LIKE '%,%' AND Miles != '-';

-- Then convert the data type
ALTER TABLE dbo.International_Miles 
ALTER COLUMN Miles FLOAT;

-- For Total_Operating_Fleet, handle hyphens and ensure NULL consistency
UPDATE dbo.Total_Operating_Fleet 
SET Total_Operating_Fleet = NULL 
WHERE Total_Operating_Fleet = '-' OR TRY_CAST(Total_Operating_Fleet AS INT) IS NULL;

-- Then convert the data type
ALTER TABLE dbo.Total_Operating_Fleet 
ALTER COLUMN Total_Operating_Fleet INT;

-- Create Cleaned Version of the Tables
-- Create cleaned version of International_Miles
SELECT 
    [Year],
    CASE 
        WHEN Miles = '-' THEN NULL
        ELSE TRY_CAST(REPLACE(Miles, ',', '') AS FLOAT)
    END AS cleaned_Miles,
    [Airline],
    [FlightNum]
INTO dbo.cleaned_International_Miles
FROM dbo.International_Miles;

-- Create cleaned version of Total_Operating_Fleet
SELECT 
    [Year],
    CASE 
        WHEN Total_Operating_Fleet = '-' THEN NULL
        ELSE TRY_CAST(Total_Operating_Fleet AS INT)
    END AS cleaned_Total_Operating_Fleet,
    [Airline],
    [FlightNum],
    [Dates]
INTO dbo.cleaned_Total_Operating_Fleet
FROM dbo.Total_Operating_Fleet;

-- Alternative
-- Add cleaned columns to the existing tables
ALTER TABLE dbo.International_Miles 
ADD cleaned_Miles FLOAT;

ALTER TABLE dbo.Total_Operating_Fleet 
ADD cleaned_Total_Operating_Fleet INT;

-- Update the cleaned columns with converted values
UPDATE dbo.International_Miles 
SET cleaned_Miles = CASE 
    WHEN Miles = '-' THEN NULL
    ELSE TRY_CAST(REPLACE(Miles, ',', '') AS FLOAT)
END;

UPDATE dbo.Total_Operating_Fleet 
SET cleaned_Total_Operating_Fleet = CASE 
    WHEN Total_Operating_Fleet = '-' THEN NULL
    ELSE TRY_CAST(Total_Operating_Fleet AS INT)
END;

-- Join Aircraft_Type and Airline to Order_Cost
SELECT 
    oc.[Current],
    oc.[Future],
    oc.[Historic],
    oc.[Total],
    oc.[Orders],
    oc.[Unit_Cost],
    oc.[Total_Cost_Current],
    oc.[Average_Age],
    oc.[FlightNum],
    oc.[Aircraft_ID],
    at.[Aircraft_Type],
    al.[Parent_Airline],
    al.[Airline]
INTO dbo.Order_Cost_expanded
FROM dbo.Order_Cost oc
LEFT JOIN dbo.Aircraft_Type at ON oc.Aircraft_ID = at.Aircraft_ID
LEFT JOIN dbo.Airline al ON oc.FlightNum = al.FlightNum;