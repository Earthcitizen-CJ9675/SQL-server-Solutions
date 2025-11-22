-- Distinct values from yr_0.atemp
SELECT DISTINCT atemp
FROM yr_0
ORDER BY atemp;

-- Distinct values from yr_1.hum  
SELECT DISTINCT hum
FROM yr_1
ORDER BY hum;


-- Check for non-numeric values
-- Check for non-numeric values in yr_0.atemp
SELECT atemp
FROM yr_0
WHERE TRY_CAST(atemp AS FLOAT) IS NULL AND atemp IS NOT NULL;

-- Check for non-numeric values in yr_1.hum
SELECT hum
FROM yr_1
WHERE TRY_CAST(hum AS FLOAT) IS NULL AND hum IS NOT NULL;



-- Checking for Null Values
-- Check for NULL or empty values in yr_0 table
SELECT 
    'yr_0' as table_name,
    COUNT(*) as total_rows,
    SUM(CASE WHEN dteday IS NULL THEN 1 ELSE 0 END) as null_dteday,
    SUM(CASE WHEN season IS NULL THEN 1 ELSE 0 END) as null_season,
    SUM(CASE WHEN yr IS NULL THEN 1 ELSE 0 END) as null_yr,
    SUM(CASE WHEN mnth IS NULL THEN 1 ELSE 0 END) as null_mnth,
    SUM(CASE WHEN hr IS NULL THEN 1 ELSE 0 END) as null_hr,
    SUM(CASE WHEN holiday IS NULL THEN 1 ELSE 0 END) as null_holiday,
    SUM(CASE WHEN weekday IS NULL THEN 1 ELSE 0 END) as null_weekday,
    SUM(CASE WHEN workingday IS NULL THEN 1 ELSE 0 END) as null_workingday,
    SUM(CASE WHEN weathersit IS NULL THEN 1 ELSE 0 END) as null_weathersit,
    SUM(CASE WHEN temp IS NULL THEN 1 ELSE 0 END) as null_temp,
    SUM(CASE WHEN atemp IS NULL OR LTRIM(RTRIM(atemp)) = '' THEN 1 ELSE 0 END) as null_or_empty_atemp,
    SUM(CASE WHEN hum IS NULL THEN 1 ELSE 0 END) as null_hum,
    SUM(CASE WHEN windspeed IS NULL THEN 1 ELSE 0 END) as null_windspeed,
    SUM(CASE WHEN rider_type IS NULL OR LTRIM(RTRIM(rider_type)) = '' THEN 1 ELSE 0 END) as null_or_empty_rider_type,
    SUM(CASE WHEN riders IS NULL THEN 1 ELSE 0 END) as null_riders
FROM yr_0

UNION ALL

-- Check for NULL or empty values in yr_1 table
SELECT 
    'yr_1' as table_name,
    COUNT(*) as total_rows,
    SUM(CASE WHEN dteday IS NULL THEN 1 ELSE 0 END) as null_dteday,
    SUM(CASE WHEN season IS NULL THEN 1 ELSE 0 END) as null_season,
    SUM(CASE WHEN yr IS NULL THEN 1 ELSE 0 END) as null_yr,
    SUM(CASE WHEN mnth IS NULL THEN 1 ELSE 0 END) as null_mnth,
    SUM(CASE WHEN hr IS NULL THEN 1 ELSE 0 END) as null_hr,
    SUM(CASE WHEN holiday IS NULL THEN 1 ELSE 0 END) as null_holiday,
    SUM(CASE WHEN weekday IS NULL THEN 1 ELSE 0 END) as null_weekday,
    SUM(CASE WHEN workingday IS NULL THEN 1 ELSE 0 END) as null_workingday,
    SUM(CASE WHEN weathersit IS NULL THEN 1 ELSE 0 END) as null_weathersit,
    SUM(CASE WHEN temp IS NULL THEN 1 ELSE 0 END) as null_temp,
    SUM(CASE WHEN atemp IS NULL THEN 1 ELSE 0 END) as null_atemp,
    SUM(CASE WHEN hum IS NULL OR LTRIM(RTRIM(hum)) = '' THEN 1 ELSE 0 END) as null_or_empty_hum,
    SUM(CASE WHEN windspeed IS NULL THEN 1 ELSE 0 END) as null_windspeed,
    SUM(CASE WHEN rider_type IS NULL OR LTRIM(RTRIM(rider_type)) = '' THEN 1 ELSE 0 END) as null_or_empty_rider_type,
    SUM(CASE WHEN riders IS NULL THEN 1 ELSE 0 END) as null_riders
FROM yr_1

UNION ALL

-- Check for NULL values in cost_table
SELECT 
    'cost_table' as table_name,
    COUNT(*) as total_rows,
    SUM(CASE WHEN yr IS NULL THEN 1 ELSE 0 END) as null_yr,
    SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END) as null_price,
    SUM(CASE WHEN COGS IS NULL THEN 1 ELSE 0 END) as null_cogs,
    NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
FROM cost_table;


-- Alternatives
-- Find rows with NULL or empty values in yr_0.atemp
SELECT *
FROM yr_0
WHERE atemp IS NULL OR LTRIM(RTRIM(atemp)) = '';

-- Find rows with NULL or empty values in yr_1.hum
SELECT *
FROM yr_1
WHERE hum IS NULL OR LTRIM(RTRIM(hum)) = '';

-- Find rows with NULL or empty values in rider_type (both tables)
SELECT 'yr_0' as table_name, *
FROM yr_0
WHERE rider_type IS NULL OR LTRIM(RTRIM(rider_type)) = ''

UNION ALL

SELECT 'yr_1' as table_name, *
FROM yr_1
WHERE rider_type IS NULL OR LTRIM(RTRIM(rider_type)) = '';



-- Data Quality Checking
-- Quick data quality check for the problematic NVARCHAR columns
SELECT 
    'yr_0.atemp' as column_name,
    COUNT(*) as total_rows,
    SUM(CASE WHEN atemp IS NULL THEN 1 ELSE 0 END) as null_count,
    SUM(CASE WHEN LTRIM(RTRIM(atemp)) = '' THEN 1 ELSE 0 END) as empty_count,
    SUM(CASE WHEN TRY_CAST(atemp AS FLOAT) IS NULL AND atemp IS NOT NULL AND LTRIM(RTRIM(atemp)) != '' THEN 1 ELSE 0 END) as non_convertible_count
FROM yr_0

UNION ALL

SELECT 
    'yr_1.hum' as column_name,
    COUNT(*) as total_rows,
    SUM(CASE WHEN hum IS NULL THEN 1 ELSE 0 END) as null_count,
    SUM(CASE WHEN LTRIM(RTRIM(hum)) = '' THEN 1 ELSE 0 END) as empty_count,
    SUM(CASE WHEN TRY_CAST(hum AS FLOAT) IS NULL AND hum IS NOT NULL AND LTRIM(RTRIM(hum)) != '' THEN 1 ELSE 0 END) as non_convertible_count
FROM yr_1;