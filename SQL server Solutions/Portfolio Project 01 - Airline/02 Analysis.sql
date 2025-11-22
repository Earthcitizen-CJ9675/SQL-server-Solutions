-- [Airline_port_country]
-- Trend Analysis
-- Yearly Performance Trends
-- Yearly passenger and freight trends
SELECT 
    Year,
    SUM(Passengers_In + Passengers_Out) AS Total_Passengers,
    SUM(Freight_In_tonnes + Freight_Out_tonnes) AS Total_Freight,
    SUM(Mail_In_tonnes + Mail_Out_tonnes) AS Total_Mail,
    AVG(Passengers_In + Passengers_Out) AS Avg_Passengers_Per_Record
FROM [dbo].[Airline_port_country]
GROUP BY Year
ORDER BY Year;

-- Monthly Seasonality Analysis
-- Monthly patterns across all years
SELECT 
    Month_num,
    AVG(Passengers_In + Passengers_Out) AS Avg_Monthly_Passengers,
    AVG(Freight_In_tonnes + Freight_Out_tonnes) AS Avg_Monthly_Freight,
    COUNT(*) AS Record_Count
FROM [dbo].[Airline_port_country]
GROUP BY Month_num
ORDER BY Month_num;

-- Top Performers Analysis
-- Top Airlines by Passenger Volume
-- Top 10 airlines by total passengers
SELECT TOP 10
    Airline,
    SUM(Passengers_In + Passengers_Out) AS Total_Passengers,
    SUM(Freight_In_tonnes + Freight_Out_tonnes) AS Total_Freight,
    COUNT(*) AS Flight_Count
FROM [dbo].[Airline_port_country]
GROUP BY Airline
ORDER BY Total_Passengers DESC;

-- Top Country Routes
-- Top 15 country routes by passenger volume
SELECT TOP 15
    Port_Country,
    SUM(Passengers_In + Passengers_Out) AS Total_Passengers,
    SUM(Freight_In_tonnes + Freight_Out_tonnes) AS Total_Freight,
    COUNT(DISTINCT Airline) AS Unique_Airlines
FROM [dbo].[Airline_port_country]
GROUP BY Port_Country
ORDER BY Total_Passengers DESC;

-- Growth Analysis
-- Year-over-Year Growth
-- YoY growth rates
WITH YearlyStats AS (
    SELECT 
        Year,
        SUM(Passengers_In + Passengers_Out) AS Total_Passengers,
        SUM(Freight_In_tonnes + Freight_Out_tonnes) AS Total_Freight,
        LAG(SUM(Passengers_In + Passengers_Out)) OVER (ORDER BY Year) AS Prev_Year_Passengers,
        LAG(SUM(Freight_In_tonnes + Freight_Out_tonnes)) OVER (ORDER BY Year) AS Prev_Year_Freight
    FROM [dbo].[Airline_port_country]
    GROUP BY Year
)
SELECT 
    Year,
    Total_Passengers,
    Total_Freight,
    CASE 
        WHEN Prev_Year_Passengers > 0 THEN 
            ((Total_Passengers - Prev_Year_Passengers) * 100.0 / Prev_Year_Passengers)
        ELSE NULL 
    END AS Passenger_Growth_Percent,
    CASE 
        WHEN Prev_Year_Freight > 0 THEN 
            ((Total_Freight - Prev_Year_Freight) * 100.0 / Prev_Year_Freight)
        ELSE NULL 
    END AS Freight_Growth_Percent
FROM YearlyStats
ORDER BY Year;

-- Correlation Analysis
-- Passenger vs Freight Correlation
-- Correlation between passengers and freight by airline
SELECT 
    Airline,
    AVG(Passengers_In + Passengers_Out) AS Avg_Passengers,
    AVG(Freight_In_tonnes + Freight_Out_tonnes) AS Avg_Freight,
    COUNT(*) AS Records_Count
FROM [dbo].[Airline_port_country]
GROUP BY Airline
HAVING COUNT(*) > 10  -- Only consider airlines with significant data
ORDER BY Avg_Passengers DESC;

-- Market Share Analysis
-- Airline Market Share by Year
-- Market share analysis
WITH YearlyTotals AS (
    SELECT 
        Year,
        SUM(Passengers_In + Passengers_Out) AS Year_Total_Passengers,
        SUM(Freight_In_tonnes + Freight_Out_tonnes) AS Year_Total_Freight
    FROM [dbo].[Airline_port_country]
    GROUP BY Year
)
SELECT 
    a.Year,
    a.Airline,
    SUM(a.Passengers_In + a.Passengers_Out) AS Airline_Passengers,
    SUM(a.Freight_In_tonnes + a.Freight_Out_tonnes) AS Airline_Freight,
    (SUM(a.Passengers_In + a.Passengers_Out) * 100.0 / y.Year_Total_Passengers) AS Passenger_Market_Share,
    (SUM(a.Freight_In_tonnes + a.Freight_Out_tonnes) * 100.0 / y.Year_Total_Freight) AS Freight_Market_Share
FROM [dbo].[Airline_port_country] a
JOIN YearlyTotals y ON a.Year = y.Year
GROUP BY a.Year, a.Airline, y.Year_Total_Passengers, y.Year_Total_Freight
ORDER BY a.Year, Passenger_Market_Share DESC;

-- Route Efficiency Analysis
-- Most Efficient Routes
-- Routes with highest passengers per flight (efficiency)
SELECT 
    Airline,
    Port_Country,
    AVG(Passengers_In + Passengers_Out) AS Avg_Passengers_Per_Record,
    AVG(Freight_In_tonnes + Freight_Out_tonnes) AS Avg_Freight_Per_Record,
    COUNT(*) AS Record_Count
FROM [dbo].[Airline_port_country]
GROUP BY Airline, Port_Country
HAVING COUNT(*) > 5  -- Only consider established routes
ORDER BY Avg_Passengers_Per_Record DESC;

-- Time Series Analysis
-- Monthly Trends for Recent Years
-- Last 5 years monthly trends
SELECT 
    Year,
    Month_num,
    SUM(Passengers_In + Passengers_Out) AS Monthly_Passengers,
    SUM(Freight_In_tonnes + Freight_Out_tonnes) AS Monthly_Freight,
    COUNT(*) AS Monthly_Records
FROM [dbo].[Airline_port_country]
WHERE Year >= (SELECT MAX(Year) - 4 FROM [dbo].[Airline_port_country])
GROUP BY Year, Month_num
ORDER BY Year, Month_num;

-- Data Quality Checks
-- Missing or Zero Value Analysis
-- Data quality: records with zero passengers and freight
SELECT 
    Year,
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN Passengers_In = 0 AND Passengers_Out = 0 THEN 1 ELSE 0 END) AS Zero_Passenger_Records,
    SUM(CASE WHEN Freight_In_tonnes = 0 AND Freight_Out_tonnes = 0 THEN 1 ELSE 0 END) AS Zero_Freight_Records,
    (SUM(CASE WHEN Passengers_In = 0 AND Passengers_Out = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) AS Zero_Passenger_Percent
FROM [dbo].[Airline_port_country]
GROUP BY Year
ORDER BY Year;

-- Comparative Analysis
-- Inbound vs Outbound Analysis
-- Compare inbound vs outbound traffic
SELECT 
    Year,
    SUM(Passengers_In) AS Total_Passengers_In,
    SUM(Passengers_Out) AS Total_Passengers_Out,
    SUM(Freight_In_tonnes) AS Total_Freight_In,
    SUM(Freight_Out_tonnes) AS Total_Freight_Out,
    (SUM(Passengers_In) - SUM(Passengers_Out)) AS Passenger_Net_Flow,
    (SUM(Freight_In_tonnes) - SUM(Freight_Out_tonnes)) AS Freight_Net_Flow
FROM [dbo].[Airline_port_country]
GROUP BY Year
ORDER BY Year;



-- [cleaned_International_Miles]
-- Miles Distribution Analysis
-- Summary statistics for miles (excluding nulls)
WITH PercentileCTE AS (
    SELECT 
        Airline,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY cleaned_Miles) OVER (PARTITION BY Airline) as Median_Miles
    FROM [dbo].[cleaned_International_Miles]
    WHERE cleaned_Miles IS NOT NULL
)
SELECT 
    a.Airline,
    COUNT(a.cleaned_Miles) as Records_With_Miles,
    ROUND(MIN(a.cleaned_Miles), 2) as Min_Miles,
    ROUND(MAX(a.cleaned_Miles), 2) as Max_Miles,
    ROUND(AVG(a.cleaned_Miles), 2) as Avg_Miles,
    ROUND(STDEV(a.cleaned_Miles), 2) as StdDev_Miles,
    ROUND(MIN(p.Median_Miles), 2) as Median_Miles
FROM [dbo].[cleaned_International_Miles] a
JOIN PercentileCTE p ON a.Airline = p.Airline
WHERE a.cleaned_Miles IS NOT NULL
GROUP BY a.Airline
ORDER BY Avg_Miles DESC;

-- Year-over-Year Trend Analysis
-- Yearly miles trends
SELECT 
    Year,
    COUNT(cleaned_Miles) as Flights_With_Miles,
    ROUND(AVG(cleaned_Miles), 2) as Avg_Miles_Per_Flight,
    ROUND(SUM(cleaned_Miles), 2) as Total_Miles,
    ROUND(MAX(cleaned_Miles), 2) as Longest_Flight
FROM [dbo].[cleaned_International_Miles]
WHERE cleaned_Miles IS NOT NULL
GROUP BY Year
ORDER BY Year;

-- Airline Performance Analysis
-- Top airlines by average miles
SELECT 
    Airline,
    COUNT(cleaned_Miles) as Total_Flights,
    ROUND(AVG(cleaned_Miles), 2) as Avg_Miles,
    ROUND(SUM(cleaned_Miles), 2) as Total_Miles_Flown
FROM [dbo].[cleaned_International_Miles]
WHERE cleaned_Miles IS NOT NULL
GROUP BY Airline
ORDER BY Avg_Miles DESC;

-- Flight Pattern Analysis
-- Most frequent flight numbers
SELECT 
    FlightNum,
    Airline,
    COUNT(*) as Frequency,
    ROUND(AVG(cleaned_Miles), 2) as Avg_Miles
FROM [dbo].[cleaned_International_Miles]
WHERE cleaned_Miles IS NOT NULL
GROUP BY FlightNum, Airline
HAVING COUNT(*) > 1
ORDER BY Frequency DESC, Avg_Miles DESC;

-- Flight distance categories
SELECT 
    CASE 
        WHEN cleaned_Miles < 1000 THEN 'Short (<1000)'
        WHEN cleaned_Miles BETWEEN 1000 AND 3000 THEN 'Medium (1000-3000)'
        WHEN cleaned_Miles BETWEEN 3001 AND 6000 THEN 'Long (3001-6000)'
        ELSE 'Very Long (>6000)'
    END as Distance_Category,
    COUNT(*) as Flight_Count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(cleaned_Miles) FROM [dbo].[cleaned_International_Miles]), 2) as Percentage
FROM [dbo].[cleaned_International_Miles]
WHERE cleaned_Miles IS NOT NULL
GROUP BY 
    CASE 
        WHEN cleaned_Miles < 1000 THEN 'Short (<1000)'
        WHEN cleaned_Miles BETWEEN 1000 AND 3000 THEN 'Medium (1000-3000)'
        WHEN cleaned_Miles BETWEEN 3001 AND 6000 THEN 'Long (3001-6000)'
        ELSE 'Very Long (>6000)'
    END
ORDER BY Flight_Count DESC;

-- Data Integrity Checks
-- Identify potential data issues
SELECT 
    Year,
    Airline,
    FlightNum,
    cleaned_Miles
FROM [dbo].[cleaned_International_Miles]
WHERE cleaned_Miles IS NOT NULL 
  AND (cleaned_Miles <= 0 OR cleaned_Miles > 15000) -- Check for outliers
ORDER BY cleaned_Miles DESC;




-- [cleaned_Total_Operating_Fleet]
-- Fleet Size Trend Analysis
-- Yearly fleet size trends (excluding NULL values)
SELECT 
    Year,
    COUNT(*) as Records_Count,
    AVG(CAST(cleaned_Total_Operating_Fleet AS FLOAT)) as Avg_Fleet_Size,
    MIN(cleaned_Total_Operating_Fleet) as Min_Fleet_Size,
    MAX(cleaned_Total_Operating_Fleet) as Max_Fleet_Size,
    SUM(cleaned_Total_Operating_Fleet) as Total_Fleet_Size
FROM [dbo].[cleaned_Total_Operating_Fleet]
WHERE cleaned_Total_Operating_Fleet IS NOT NULL
GROUP BY Year
ORDER BY Year;

-- Airline Performance Comparison
-- Airline fleet size analysis
SELECT 
    Airline,
    COUNT(*) as Records_Count,
    AVG(CAST(cleaned_Total_Operating_Fleet AS FLOAT)) as Avg_Fleet_Size,
    MIN(cleaned_Total_Operating_Fleet) as Min_Fleet_Size,
    MAX(cleaned_Total_Operating_Fleet) as Max_Fleet_Size,
    SUM(cleaned_Total_Operating_Fleet) as Total_Fleet_Size,
    COUNT(DISTINCT Year) as Years_Active
FROM [dbo].[cleaned_Total_Operating_Fleet]
WHERE cleaned_Total_Operating_Fleet IS NOT NULL
GROUP BY Airline
ORDER BY Avg_Fleet_Size DESC;

-- Year-over-Year Growth Analysis**
-- Year-over-year fleet growth by airline
WITH YearlyData AS (
    SELECT 
        Airline,
        Year,
        AVG(CAST(cleaned_Total_Operating_Fleet AS FLOAT)) as Avg_Fleet_Size
    FROM [dbo].[cleaned_Total_Operating_Fleet]
    WHERE cleaned_Total_Operating_Fleet IS NOT NULL
    GROUP BY Airline, Year
),
GrowthData AS (
    SELECT 
        Airline,
        Year,
        Avg_Fleet_Size,
        LAG(Avg_Fleet_Size) OVER (PARTITION BY Airline ORDER BY Year) as Prev_Year_Fleet
    FROM YearlyData
)
SELECT 
    Airline,
    Year,
    Avg_Fleet_Size,
    Prev_Year_Fleet,
    CASE 
        WHEN Prev_Year_Fleet IS NOT NULL AND Prev_Year_Fleet != 0 THEN 
            CAST(((Avg_Fleet_Size - Prev_Year_Fleet) / Prev_Year_Fleet * 100) AS DECIMAL(10,2))
        ELSE NULL 
    END as YoY_Growth_Percent
FROM GrowthData
ORDER BY Airline, Year;

-- Seasonal/Date-based Analysis
-- Monthly analysis (extracting month from Dates)
SELECT 
    DATEPART(MONTH, Dates) as Month,
    COUNT(*) as Records_Count,
    AVG(CAST(cleaned_Total_Operating_Fleet AS FLOAT)) as Avg_Fleet_Size,
    MIN(cleaned_Total_Operating_Fleet) as Min_Fleet_Size,
    MAX(cleaned_Total_Operating_Fleet) as Max_Fleet_Size
FROM [dbo].[cleaned_Total_Operating_Fleet]
WHERE cleaned_Total_Operating_Fleet IS NOT NULL
GROUP BY DATEPART(MONTH, Dates)
ORDER BY Month;

-- Flight Number Analysis
-- Flight number patterns and fleet size correlation
SELECT 
    FlightNum,
    COUNT(*) as Frequency,
    AVG(CAST(cleaned_Total_Operating_Fleet AS FLOAT)) as Avg_Fleet_Size,
    MIN(cleaned_Total_Operating_Fleet) as Min_Fleet_Size,
    MAX(cleaned_Total_Operating_Fleet) as Max_Fleet_Size
FROM [dbo].[cleaned_Total_Operating_Fleet]
WHERE cleaned_Total_Operating_Fleet IS NOT NULL
GROUP BY FlightNum
HAVING COUNT(*) > 1  -- Only flight numbers with multiple records
ORDER BY Frequency DESC, Avg_Fleet_Size DESC;

-- Data Distribution Analysis**
-- Fleet size distribution analysis
SELECT 
    CASE 
        WHEN cleaned_Total_Operating_Fleet <= 50 THEN 'Small (1-50)'
        WHEN cleaned_Total_Operating_Fleet <= 200 THEN 'Medium (51-200)'
        WHEN cleaned_Total_Operating_Fleet <= 500 THEN 'Large (201-500)'
        ELSE 'Very Large (500+)'
    END as Fleet_Size_Category,
    COUNT(*) as Record_Count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [dbo].[cleaned_Total_Operating_Fleet] WHERE cleaned_Total_Operating_Fleet IS NOT NULL) AS DECIMAL(5,2)) as Percentage
FROM [dbo].[cleaned_Total_Operating_Fleet]
WHERE cleaned_Total_Operating_Fleet IS NOT NULL
GROUP BY 
    CASE 
        WHEN cleaned_Total_Operating_Fleet <= 50 THEN 'Small (1-50)'
        WHEN cleaned_Total_Operating_Fleet <= 200 THEN 'Medium (51-200)'
        WHEN cleaned_Total_Operating_Fleet <= 500 THEN 'Large (201-500)'
        ELSE 'Very Large (500+)'
    END
ORDER BY Record_Count DESC;

-- Top Performers Analysis
-- Top airlines by maximum fleet size each year
WITH RankedAirlines AS (
    SELECT 
        Year,
        Airline,
        cleaned_Total_Operating_Fleet as Fleet_Size,
        RANK() OVER (PARTITION BY Year ORDER BY cleaned_Total_Operating_Fleet DESC) as Rank
    FROM [dbo].[cleaned_Total_Operating_Fleet]
    WHERE cleaned_Total_Operating_Fleet IS NOT NULL
)
SELECT 
    Year,
    Airline,
    Fleet_Size
FROM RankedAirlines
WHERE Rank = 1
ORDER BY Year;




-- [Order_Cost_expanded]
-- Data Quality & Completeness Analysis
-- Check data completeness and null patterns
SELECT 
    COUNT(*) as total_rows,
    SUM(CASE WHEN [Current] IS NULL THEN 1 ELSE 0 END) as null_current,
    SUM(CASE WHEN [Future] IS NULL THEN 1 ELSE 0 END) as null_future,
    SUM(CASE WHEN [Historic] IS NULL THEN 1 ELSE 0 END) as null_historic,
    SUM(CASE WHEN [Total] IS NULL THEN 1 ELSE 0 END) as null_total,
    SUM(CASE WHEN [Orders] IS NULL THEN 1 ELSE 0 END) as null_orders,
    SUM(CASE WHEN [Unit_Cost] IS NULL THEN 1 ELSE 0 END) as null_unit_cost,
    SUM(CASE WHEN [Total_Cost_Current] IS NULL THEN 1 ELSE 0 END) as null_total_cost,
    SUM(CASE WHEN [Average_Age] IS NULL THEN 1 ELSE 0 END) as null_avg_age
FROM [dbo].[Order_Cost_expanded];

-- Airline Performance Analysis
-- Top airlines by current fleet size and costs
SELECT TOP 20
    [Parent_Airline],
    [Airline],
    COUNT(*) as aircraft_count,
    SUM([Current]) as total_current_fleet,
    SUM([Future]) as total_future_orders,
    SUM([Historic]) as total_historic,
    AVG([Unit_Cost]) as avg_unit_cost,
    SUM([Total_Cost_Current]) as total_current_cost,
    AVG([Average_Age]) as avg_fleet_age
FROM [dbo].[Order_Cost_expanded]
WHERE [Current] IS NOT NULL
GROUP BY [Parent_Airline], [Airline]
ORDER BY total_current_cost DESC;

-- Aircraft Type Analysis
-- Analyze aircraft types by cost and age
SELECT 
    [Aircraft_Type],
    COUNT(*) as count,
    AVG([Unit_Cost]) as avg_unit_cost,
    AVG([Total_Cost_Current]) as avg_total_cost,
    AVG([Average_Age]) as avg_age,
    SUM([Current]) as total_in_service,
    SUM([Future]) as total_on_order
FROM [dbo].[Order_Cost_expanded]
WHERE [Aircraft_Type] IS NOT NULL
GROUP BY [Aircraft_Type]
ORDER BY avg_unit_cost DESC;

-- Cost Analysis and Outliers
-- Identify cost outliers and unusual patterns
SELECT 
    [FlightNum],
    [Aircraft_Type],
    [Airline],
    [Unit_Cost],
    [Total_Cost_Current],
    [Current],
    [Average_Age]
FROM [dbo].[Order_Cost_expanded]
WHERE 
    [Unit_Cost] > (SELECT AVG([Unit_Cost]) + 3 * STDEV([Unit_Cost]) FROM [dbo].[Order_Cost_expanded])
    OR [Total_Cost_Current] > (SELECT AVG([Total_Cost_Current]) + 3 * STDEV([Total_Cost_Current]) FROM [dbo].[Order_Cost_expanded])
    AND [Unit_Cost] IS NOT NULL;

-- Fleet Age vs Cost Correlation
-- Analyze relationship between fleet age and costs
SELECT 
    CASE 
        WHEN [Average_Age] < 5 THEN '0-5 years'
        WHEN [Average_Age] < 10 THEN '5-10 years'
        WHEN [Average_Age] < 15 THEN '10-15 years'
        WHEN [Average_Age] < 20 THEN '15-20 years'
        ELSE '20+ years'
    END as age_group,
    COUNT(*) as aircraft_count,
    AVG([Unit_Cost]) as avg_unit_cost,
    AVG([Total_Cost_Current]) as avg_total_cost,
    AVG([Current]) as avg_current_fleet
FROM [dbo].[Order_Cost_expanded]
WHERE [Average_Age] IS NOT NULL
GROUP BY 
    CASE 
        WHEN [Average_Age] < 5 THEN '0-5 years'
        WHEN [Average_Age] < 10 THEN '5-10 years'
        WHEN [Average_Age] < 15 THEN '10-15 years'
        WHEN [Average_Age] < 20 THEN '15-20 years'
        ELSE '20+ years'
    END
ORDER BY age_group;

-- Order Pattern Analysis
-- Analyze ordering patterns and future growth
SELECT 
    [Parent_Airline],
    SUM([Current]) as current_fleet,
    SUM([Future]) as future_orders,
    SUM([Orders]) as total_orders,
    CASE 
        WHEN SUM([Current]) = 0 THEN NULL
        ELSE CAST(SUM([Future]) as float) / SUM([Current]) 
    END as growth_ratio,
    SUM([Total_Cost_Current]) as total_investment
FROM [dbo].[Order_Cost_expanded]
WHERE [Current] IS NOT NULL AND [Future] IS NOT NULL
GROUP BY [Parent_Airline]
HAVING SUM([Current]) > 0
ORDER BY growth_ratio DESC;

-- Data Consistency Checks
-- Validate data consistency across related columns
SELECT 
    COUNT(*) as inconsistency_count
FROM [dbo].[Order_Cost_expanded]
WHERE 
    ([Current] + [Future] + [Historic]) != [Total]
    AND [Current] IS NOT NULL 
    AND [Future] IS NOT NULL 
    AND [Historic] IS NOT NULL 
    AND [Total] IS NOT NULL;

-- Check Unit_Cost vs Total_Cost_Current relationship
SELECT 
    [FlightNum],
    [Aircraft_Type],
    [Unit_Cost],
    [Current],
    [Total_Cost_Current],
    CASE 
        WHEN [Unit_Cost] * [Current] != [Total_Cost_Current] THEN 'Mismatch'
        ELSE 'Match'
    END as cost_consistency
FROM [dbo].[Order_Cost_expanded]
WHERE [Unit_Cost] IS NOT NULL AND [Current] IS NOT NULL AND [Total_Cost_Current] IS NOT NULL;

-- Summary Statistics Report
-- Comprehensive summary report
SELECT 
    'Overall Summary' as metric,
    COUNT(*) as total_records,
    AVG([Current]) as avg_current_fleet,
    AVG([Future]) as avg_future_orders,
    AVG([Unit_Cost]) as avg_unit_cost,
    AVG([Total_Cost_Current]) as avg_total_cost,
    AVG([Average_Age]) as avg_fleet_age
FROM [dbo].[Order_Cost_expanded]
WHERE [Current] IS NOT NULL

UNION ALL

SELECT 
    'Non-Null Records Only' as metric,
    COUNT(*) as total_records,
    AVG([Current]) as avg_current_fleet,
    AVG([Future]) as avg_future_orders,
    AVG([Unit_Cost]) as avg_unit_cost,
    AVG([Total_Cost_Current]) as avg_total_cost,
    AVG([Average_Age]) as avg_fleet_age
FROM [dbo].[Order_Cost_expanded]
WHERE [Current] IS NOT NULL AND [Future] IS NOT NULL AND [Unit_Cost] IS NOT NULL;