-- Exploration of Categorical Data
-- Frequency of rider_type
SELECT 
    rider_type,
    COUNT(*) AS frequency,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Transport01_Bike_Share].[dbo].[bike_share_master_table]) AS DECIMAL(5,2)) AS percentage
FROM [Transport01_Bike_Share].[dbo].[bike_share_master_table]
GROUP BY rider_type
ORDER BY frequency DESC;

-- Frequency of weathersit
SELECT 
    weathersit,
    COUNT(*) AS frequency,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Transport01_Bike_Share].[dbo].[bike_share_master_table]) AS DECIMAL(5,2)) AS percentage
FROM [Transport01_Bike_Share].[dbo].[bike_share_master_table]
GROUP BY weathersit
ORDER BY frequency DESC;

-- Weekday distinct values
SELECT 
    weekday,
    COUNT(*) AS frequency,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Transport01_Bike_Share].[dbo].[bike_share_master_table]) AS DECIMAL(5,2)) AS percentage
FROM [Transport01_Bike_Share].[dbo].[bike_share_master_table]
GROUP BY weekday
ORDER BY frequency DESC;




-- Temporal Analysis
-- Time-based Patterns
-- Daily ridership trends
SELECT dteday, SUM(riders) as total_riders
FROM bike_share_master_table 
GROUP BY dteday
ORDER BY dteday;

-- Monthly patterns
SELECT mnth, AVG(riders) as avg_riders
FROM bike_share_master_table 
GROUP BY mnth
ORDER BY mnth;

-- Hourly patterns
SELECT hr, AVG(riders) as avg_riders
FROM bike_share_master_table 
GROUP BY hr
ORDER BY hr;

-- Weekday vs Weekend
SELECT weekday, AVG(riders) as avg_riders
FROM bike_share_master_table 
GROUP BY weekday
ORDER BY weekday;

-- Rider Behavior Analysis
-- Rider Type Segmentation
-- Rider type distribution
SELECT rider_type, 
       COUNT(*) as records,
       SUM(riders) as total_riders,
       AVG(riders) as avg_riders_per_hour
FROM bike_share_master_table 
GROUP BY rider_type;

-- Peak hours by rider type
SELECT hr, rider_type, AVG(riders) as avg_riders
FROM bike_share_master_table 
GROUP BY hr, rider_type
ORDER BY hr, rider_type;

-- Seasonal and Weather Impact
-- Weather Conditions Analysis
-- Impact of weather on ridership
SELECT weathersit, 
       AVG(riders) as avg_riders,
       round(AVG(temp),4) as avg_temperature,
       COUNT(*) as records
FROM bike_share_master_table 
GROUP BY weathersit
ORDER BY weathersit;

-- Seasonal patterns
SELECT season, 
       AVG(riders) as avg_riders,
       round(AVG(temp),4) as avg_temperature
FROM bike_share_master_table 
GROUP BY season
ORDER BY season;

-- Business Metrics Analysis
-- Revenue and Cost Analysis
-- Financial performance by time periods
SELECT 
    yr,
    mnth,
    round(SUM(riders * price),0) as total_revenue,
    round(SUM(riders * COGS),0) as total_cogs,
    round(SUM(riders * (price - COGS)),0) as total_profit,
    round(AVG(price - COGS),2) as avg_margin_per_ride
FROM bike_share_master_table 
GROUP BY yr, mnth
ORDER BY yr, mnth;

-- Rider type profitability
SELECT 
    rider_type,
    round(AVG(price),2) as avg_price,
    round(AVG(COGS),2) as avg_cogs,
    round(AVG(price - COGS),2) as avg_margin
FROM bike_share_master_table 
GROUP BY rider_type;

-- Correlation Analysis
-- Environmental Factors Correlation
-- Correlation between weather factors and ridership
WITH stats AS (
    SELECT 
        COUNT(*) as n,
        SUM(CAST(temp AS FLOAT)) as sum_temp,
        SUM(CAST(riders AS FLOAT)) as sum_riders,
        SUM(CAST(temp AS FLOAT) * CAST(temp AS FLOAT)) as sum_temp2,
        SUM(CAST(riders AS FLOAT) * CAST(riders AS FLOAT)) as sum_riders2,
        SUM(CAST(temp AS FLOAT) * CAST(riders AS FLOAT)) as sum_temp_riders,
        AVG(CAST(temp AS FLOAT)) as avg_temperature,
        AVG(CAST(hum AS FLOAT)) as avg_humidity,
        AVG(CAST(windspeed AS FLOAT)) as avg_windspeed,
        AVG(CAST(riders AS FLOAT)) as avg_riders
    FROM bike_share_master_table
)
SELECT 
    round(avg_temperature,4) as avg_temperature,
    round(avg_humidity,4) as avg_humidity,
    round(avg_windspeed,4) as avg_windspeed,
    round(avg_riders,0) as avg_riders,
    round((n * sum_temp_riders - sum_temp * sum_riders) / 
    (SQRT(n * sum_temp2 - sum_temp * sum_temp) * 
     SQRT(n * sum_riders2 - sum_riders * sum_riders)),4) as temp_riders_correlation
FROM stats;

-- Operational Day Analysis
-- Holiday and Working Day Impact
-- Holiday vs Non-holiday patterns
SELECT 
    holiday,
    workingday,
    AVG(riders) as avg_riders,
    COUNT(*) as records
FROM bike_share_master_table 
GROUP BY holiday, workingday
ORDER BY holiday, workingday;

