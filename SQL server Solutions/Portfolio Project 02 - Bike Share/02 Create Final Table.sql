-- Create a permanent table combining all data
-- Create a permanent table first
CREATE TABLE dbo.bike_share_master_table (
    dteday DATE NOT NULL,
    season TINYINT NOT NULL,
    yr TINYINT NOT NULL,
    mnth TINYINT NOT NULL,
    hr TINYINT NOT NULL,
    holiday TINYINT NOT NULL,
    weekday TINYINT NOT NULL,
    workingday BIT NOT NULL,
    weathersit TINYINT NOT NULL,
    temp FLOAT NOT NULL,
    atemp FLOAT NOT NULL,
    hum FLOAT NOT NULL,
    windspeed FLOAT NOT NULL,
    rider_type NVARCHAR(50) NOT NULL,
    riders INT NOT NULL,
    price FLOAT NOT NULL,
    COGS FLOAT NOT NULL
);

-- Insert data from yr_0 with conversion
INSERT INTO dbo.bike_share_master_table
SELECT 
    y0.dteday,
    y0.season,
    y0.yr,
    y0.mnth,
    y0.hr,
    y0.holiday,
    y0.weekday,
    y0.workingday,
    y0.weathersit,
    y0.temp,
    CAST(y0.atemp AS FLOAT) AS atemp,  -- Convert nvarchar to float
    y0.hum,
    y0.windspeed,
    y0.rider_type,
    y0.riders,
    ct.price,
    ct.COGS
FROM dbo.yr_0 y0
INNER JOIN dbo.cost_table ct ON y0.yr = ct.yr;

-- Insert data from yr_1 with conversion
INSERT INTO dbo.bike_share_master_table
SELECT 
    y1.dteday,
    y1.season,
    y1.yr,
    y1.mnth,
    y1.hr,
    CAST(y1.holiday AS TINYINT) AS holiday,  -- Convert bit to tinyint for consistency
    y1.weekday,
    y1.workingday,
    y1.weathersit,
    y1.temp,
    y1.atemp,
    CAST(y1.hum AS FLOAT) AS hum,  -- Convert nvarchar to float
    y1.windspeed,
    y1.rider_type,
    y1.riders,
    ct.price,
    ct.COGS
FROM dbo.yr_1 y1
INNER JOIN dbo.cost_table ct ON y1.yr = ct.yr;




-- ALTERNATIVE APPROACH
-- using SELECT INTO
-- Create combined table using SELECT INTO
SELECT 
    y0.dteday,
    y0.season,
    y0.yr,
    y0.mnth,
    y0.hr,
    y0.holiday,
    y0.weekday,
    y0.workingday,
    y0.weathersit,
    y0.temp,
    CAST(y0.atemp AS FLOAT) AS atemp,  -- Convert nvarchar to float
    y0.hum,
    y0.windspeed,
    y0.rider_type,
    y0.riders,
    ct.price,
    ct.COGS
INTO dbo.bike_share_master_table
FROM dbo.yr_0 y0
INNER JOIN dbo.cost_table ct ON y0.yr = ct.yr;

-- Append yr_1 data
INSERT INTO dbo.bike_share_master_table
SELECT 
    y1.dteday,
    y1.season,
    y1.yr,
    y1.mnth,
    y1.hr,
    CAST(y1.holiday AS TINYINT) AS holiday,  -- Convert bit to tinyint for consistency
    y1.weekday,
    y1.workingday,
    y1.weathersit,
    y1.temp,
    y1.atemp,
    CAST(y1.hum AS FLOAT) AS hum,  -- Convert nvarchar to float
    y1.windspeed,
    y1.rider_type,
    y1.riders,
    ct.price,
    ct.COGS
FROM dbo.yr_1 y1
INNER JOIN dbo.cost_table ct ON y1.yr = ct.yr;

-- Comprehensive duplicate analysis
WITH duplicate_analysis AS (
    SELECT 
        dteday, season, yr, mnth, hr, holiday, weekday, workingday,
        weathersit, temp, atemp, hum, windspeed, rider_type, riders, price, COGS,
        COUNT(*) as occurrence_count
    FROM bike_share_master_table
    GROUP BY 
        dteday, season, yr, mnth, hr, holiday, weekday, workingday,
        weathersit, temp, atemp, hum, windspeed, rider_type, riders, price, COGS
)
SELECT 
    -- Presence of duplicates
    (SELECT COUNT(*) FROM duplicate_analysis WHERE occurrence_count > 1) as duplicate_sets_count,
    
    -- Total rows involved in duplication
    (SELECT SUM(occurrence_count) FROM duplicate_analysis WHERE occurrence_count > 1) as total_duplicate_rows,
    
    -- Percentage of data that are duplicates
    CAST(
        (SELECT SUM(occurrence_count) FROM duplicate_analysis WHERE occurrence_count > 1) * 100.0 / 
        (SELECT SUM(occurrence_count) FROM duplicate_analysis)
    AS DECIMAL(10,2)) as duplicate_percentage,
    
    -- Most frequent duplicates
    (SELECT MAX(occurrence_count) FROM duplicate_analysis WHERE occurrence_count > 1) as max_duplicate_occurrences;