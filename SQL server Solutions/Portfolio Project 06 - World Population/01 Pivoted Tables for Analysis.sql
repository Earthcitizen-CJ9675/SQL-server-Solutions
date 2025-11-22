-- Create demography pivot table
SELECT 
    [Location_or_Region],
    [Year],
    [Population aged 0 to 14 years old (percentage)],
    [Population aged 60+ years old (percentage)],
    [Population density],
    [Population mid-year estimates (millions)],
    [Population mid-year estimates for females (millions)],
    [Population mid-year estimates for males (millions)],
    [Sex ratio (males per 100 females)],
    [Surface area (thousand km2)]
INTO dbo.demography_pivot
FROM (
    SELECT 
        [column2] AS [Location_or_Region],
        [Year],
        [Series],
        [Value]
    FROM dbo.Demography_2010_2024
) AS SourceTable
PIVOT (
    MAX([Value])
    FOR [Series] IN (
        [Population aged 0 to 14 years old (percentage)],
        [Population aged 60+ years old (percentage)],
        [Population density],
        [Population mid-year estimates (millions)],
        [Population mid-year estimates for females (millions)],
        [Population mid-year estimates for males (millions)],
        [Sex ratio (males per 100 females)],
        [Surface area (thousand km2)]
    )
) AS PivotTable;

-- Create fertility pivot table
SELECT 
    [Location_or_Region],
    [Year],
    [Life expectancy at birth for both sexes (years)],
    [Life expectancy at birth for females (years)],
    [Life expectancy at birth for males (years)],
    [Maternal mortality ratio (deaths per 100,000 population)],
    [Population annual rate of increase (percent)],
    [Total fertility rate (children per women)],
    [Under five mortality rate for both sexes (per 1,000 live births)]
INTO dbo.fertility_pivot
FROM (
    SELECT 
        [column2] AS [Location_or_Region],
        [Year],
        [Series],
        [Value]
    FROM dbo.Fertility_2010_2024
) AS SourceTable
PIVOT (
    MAX([Value])
    FOR [Series] IN (
        [Life expectancy at birth for both sexes (years)],
        [Life expectancy at birth for females (years)],
        [Life expectancy at birth for males (years)],
        [Maternal mortality ratio (deaths per 100,000 population)],
        [Population annual rate of increase (percent)],
        [Total fertility rate (children per women)],
        [Under five mortality rate for both sexes (per 1,000 live births)]
    )
) AS PivotTable;

-- Verify the pivot tables were created successfully
SELECT 
    'demography_pivot' AS Table_Name,
    COUNT(*) AS Row_Count
FROM dbo.demography_pivot

UNION ALL

SELECT 
    'fertility_pivot' AS Table_Name,
    COUNT(*) AS Row_Count
FROM dbo.fertility_pivot;

-- Show column structure of the new tables
SELECT 
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'demography_pivot'
ORDER BY ORDINAL_POSITION;

SELECT 
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'fertility_pivot'
ORDER BY ORDINAL_POSITION;




-- ALTERNATIVE
-- Dynamic approach for demography pivot
DECLARE @demography_columns NVARCHAR(MAX);
DECLARE @demography_sql NVARCHAR(MAX);

SELECT @demography_columns = STRING_AGG(QUOTENAME([Series]), ', ')
FROM (
    SELECT DISTINCT [Series]
    FROM dbo.Demography_2010_2024
) AS series;

SET @demography_sql = N'
SELECT 
    [Location_or_Region],
    [Year],
    ' + @demography_columns + '
INTO dbo.demography_pivot
FROM (
    SELECT 
        [column2] AS [Location_or_Region],
        [Year],
        [Series],
        [Value]
    FROM dbo.Demography_2010_2024
) AS SourceTable
PIVOT (
    MAX([Value])
    FOR [Series] IN (' + @demography_columns + ')
) AS PivotTable;';

EXEC sp_executesql @demography_sql;

-- Dynamic approach for fertility pivot
DECLARE @fertility_columns NVARCHAR(MAX);
DECLARE @fertility_sql NVARCHAR(MAX);

SELECT @fertility_columns = STRING_AGG(QUOTENAME([Series]), ', ')
FROM (
    SELECT DISTINCT [Series]
    FROM dbo.Fertility_2010_2024
) AS series;

SET @fertility_sql = N'
SELECT 
    [Location_or_Region],
    [Year],
    ' + @fertility_columns + '
INTO dbo.fertility_pivot
FROM (
    SELECT 
        [column2] AS [Location_or_Region],
        [Year],
        [Series],
        [Value]
    FROM dbo.Fertility_2010_2024
) AS SourceTable
PIVOT (
    MAX([Value])
    FOR [Series] IN (' + @fertility_columns + ')
) AS PivotTable;';

EXEC sp_executesql @fertility_sql;