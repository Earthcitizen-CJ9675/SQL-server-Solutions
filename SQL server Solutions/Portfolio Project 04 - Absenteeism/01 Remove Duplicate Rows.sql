-- Verify what will be deleted
WITH CTE_Duplicates AS (
    SELECT 
        ID,
        ROW_NUMBER() OVER (
            PARTITION BY 
                Reason_for_absence,
                Month_of_absence,
                Day_of_the_week,
                Seasons,
                Transportation_expense,
                Distance_from_Residence_to_Work,
                Service_time,
                Age,
                Work_load_Average_day,
                Hit_target,
                Disciplinary_failure,
                Education,
                Son,
                Social_drinker,
                Social_smoker,
                Pet,
                Weight,
                Height,
                Body_mass_index,
                Absenteeism_time_in_hours
            ORDER BY ID
        ) AS RowNum
    FROM dbo.Absenteeism_Main
)
SELECT 
    COUNT(*) AS RowsToDelete,
    (SELECT COUNT(*) FROM dbo.Absenteeism_Main) AS TotalRowsBefore,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dbo.Absenteeism_Main), 2) AS PercentageToDelete
FROM CTE_Duplicates
WHERE RowNum > 1;

-- Remove duplicates using ROW_NUMBER()
WITH CTE_Duplicates AS (
    SELECT 
        ID,
        ROW_NUMBER() OVER (
            PARTITION BY 
                Reason_for_absence,
                Month_of_absence,
                Day_of_the_week,
                Seasons,
                Transportation_expense,
                Distance_from_Residence_to_Work,
                Service_time,
                Age,
                Work_load_Average_day,
                Hit_target,
                Disciplinary_failure,
                Education,
                Son,
                Social_drinker,
                Social_smoker,
                Pet,
                Weight,
                Height,
                Body_mass_index,
                Absenteeism_time_in_hours
            ORDER BY ID  -- Keeps the lowest ID, change to ORDER BY ID DESC to keep highest ID
        ) AS RowNum
    FROM dbo.Absenteeism_Main
)
DELETE FROM CTE_Duplicates
WHERE RowNum > 1;

-- Alternative method using MIN(ID)
WITH CTE_KeepRows AS (
    SELECT 
        MIN(ID) AS KeepID
    FROM dbo.Absenteeism_Main
    GROUP BY 
        Reason_for_absence,
        Month_of_absence,
        Day_of_the_week,
        Seasons,
        Transportation_expense,
        Distance_from_Residence_to_Work,
        Service_time,
        Age,
        Work_load_Average_day,
        Hit_target,
        Disciplinary_failure,
        Education,
        Son,
        Social_drinker,
        Social_smoker,
        Pet,
        Weight,
        Height,
        Body_mass_index,
        Absenteeism_time_in_hours
)
DELETE FROM dbo.Absenteeism_Main
WHERE ID NOT IN (SELECT KeepID FROM CTE_KeepRows);

-- Safer approach using temporary table (preserves original data)
BEGIN TRANSACTION;

-- Create temp table with unique rows
SELECT DISTINCT
    Reason_for_absence,
    Month_of_absence,
    Day_of_the_week,
    Seasons,
    Transportation_expense,
    Distance_from_Residence_to_Work,
    Service_time,
    Age,
    Work_load_Average_day,
    Hit_target,
    Disciplinary_failure,
    Education,
    Son,
    Social_drinker,
    Social_smoker,
    Pet,
    Weight,
    Height,
    Body_mass_index,
    Absenteeism_time_in_hours
INTO #TempUniqueRows
FROM dbo.Absenteeism_Main;

-- Truncate original table
TRUNCATE TABLE dbo.Absenteeism_Main;

-- Reinsert unique rows with new IDs
INSERT INTO dbo.Absenteeism_Main (
    Reason_for_absence,
    Month_of_absence,
    Day_of_the_week,
    Seasons,
    Transportation_expense,
    Distance_from_Residence_to_Work,
    Service_time,
    Age,
    Work_load_Average_day,
    Hit_target,
    Disciplinary_failure,
    Education,
    Son,
    Social_drinker,
    Social_smoker,
    Pet,
    Weight,
    Height,
    Body_mass_index,
    Absenteeism_time_in_hours
)
SELECT 
    Reason_for_absence,
    Month_of_absence,
    Day_of_the_week,
    Seasons,
    Transportation_expense,
    Distance_from_Residence_to_Work,
    Service_time,
    Age,
    Work_load_Average_day,
    Hit_target,
    Disciplinary_failure,
    Education,
    Son,
    Social_drinker,
    Social_smoker,
    Pet,
    Weight,
    Height,
    Body_mass_index,
    Absenteeism_time_in_hours
FROM #TempUniqueRows;

-- Drop temp table
DROP TABLE #TempUniqueRows;

COMMIT TRANSACTION;

-- SAFEST APPROACH: Create backup and then remove duplicates
BEGIN TRANSACTION;

-- Step 1: Create backup table
SELECT * 
INTO dbo.Absenteeism_Main_Backup
FROM dbo.Absenteeism_Main;

-- Step 2: Verify backup
SELECT 
    (SELECT COUNT(*) FROM dbo.Absenteeism_Main) AS OriginalCount,
    (SELECT COUNT(*) FROM dbo.Absenteeism_Main_Backup) AS BackupCount;

-- Step 3: Remove duplicates using ROW_NUMBER()
WITH CTE_Duplicates AS (
    SELECT 
        ID,
        ROW_NUMBER() OVER (
            PARTITION BY 
                Reason_for_absence,
                Month_of_absence,
                Day_of_the_week,
                Seasons,
                Transportation_expense,
                Distance_from_Residence_to_Work,
                Service_time,
                Age,
                Work_load_Average_day,
                Hit_target,
                Disciplinary_failure,
                Education,
                Son,
                Social_drinker,
                Social_smoker,
                Pet,
                Weight,
                Height,
                Body_mass_index,
                Absenteeism_time_in_hours
            ORDER BY ID
        ) AS RowNum
    FROM dbo.Absenteeism_Main
)
DELETE FROM CTE_Duplicates
WHERE RowNum > 1;

-- Step 4: Verify results
SELECT 
    (SELECT COUNT(*) FROM dbo.Absenteeism_Main_Backup) AS BeforeCount,
    (SELECT COUNT(*) FROM dbo.Absenteeism_Main) AS AfterCount,
    (SELECT COUNT(*) FROM dbo.Absenteeism_Main_Backup) - 
    (SELECT COUNT(*) FROM dbo.Absenteeism_Main) AS RowsRemoved;

-- Step 5: If satisfied, commit; if not, rollback
-- COMMIT TRANSACTION;
-- ROLLBACK TRANSACTION;

-- Verify no duplicates remain
WITH CTE_DuplicateCheck AS (
    SELECT 
        Reason_for_absence,
        Month_of_absence,
        Day_of_the_week,
        Seasons,
        Transportation_expense,
        Distance_from_Residence_to_Work,
        Service_time,
        Age,
        Work_load_Average_day,
        Hit_target,
        Disciplinary_failure,
        Education,
        Son,
        Social_drinker,
        Social_smoker,
        Pet,
        Weight,
        Height,
        Body_mass_index,
        Absenteeism_time_in_hours,
        COUNT(*) AS Occurrences
    FROM dbo.Absenteeism_Main
    GROUP BY 
        Reason_for_absence,
        Month_of_absence,
        Day_of_the_week,
        Seasons,
        Transportation_expense,
        Distance_from_Residence_to_Work,
        Service_time,
        Age,
        Work_load_Average_day,
        Hit_target,
        Disciplinary_failure,
        Education,
        Son,
        Social_drinker,
        Social_smoker,
        Pet,
        Weight,
        Height,
        Body_mass_index,
        Absenteeism_time_in_hours
    HAVING COUNT(*) > 1
)
SELECT 
    CASE 
        WHEN COUNT(*) = 0 THEN 'No duplicates found'
        ELSE 'Duplicates still exist: ' + CAST(COUNT(*) AS VARCHAR(10)) + ' groups'
    END AS Result
FROM CTE_DuplicateCheck;







-- Permanent Table without duplicates
-- Using ROW_NUMBER() to identify and remove duplicates
WITH CTE_Deduplicate AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY 
                   [Reason_for_absence],
                   [Month_of_absence],
                   [Day_of_the_week],
                   [Seasons],
                   [Transportation_expense],
                   [Distance_from_Residence_to_Work],
                   [Service_time],
                   [Age],
                   [Work_load_Average_day],
                   [Hit_target],
                   [Disciplinary_failure],
                   [Education],
                   [Son],
                   [Social_drinker],
                   [Social_smoker],
                   [Pet],
                   [Weight],
                   [Height],
                   [Body_mass_index],
                   [Absenteeism_time_in_hours]
               ORDER BY [ID]
           ) as row_num
    FROM [Absenteeism01].[dbo].[Absenteeism_Main]
)
SELECT 
    [ID],
    [Reason_for_absence],
    [Month_of_absence],
    [Day_of_the_week],
    [Seasons],
    [Transportation_expense],
    [Distance_from_Residence_to_Work],
    [Service_time],
    [Age],
    [Work_load_Average_day],
    [Hit_target],
    [Disciplinary_failure],
    [Education],
    [Son],
    [Social_drinker],
    [Social_smoker],
    [Pet],
    [Weight],
    [Height],
    [Body_mass_index],
    [Absenteeism_time_in_hours]
INTO [Absenteeism_Main_Cleaned]
FROM CTE_Deduplicate
WHERE row_num = 1;




-- Check row counts
SELECT 
    (SELECT COUNT(*) FROM [Absenteeism01].[dbo].[Absenteeism_Main]) as OriginalCount,
    (SELECT COUNT(*) FROM [Absenteeism_Main_Cleaned]) as CleanedCount;

-- Check for any remaining duplicates (should return 0 rows)
SELECT 
    [Reason_for_absence],
    [Month_of_absence],
    [Day_of_the_week],
    [Seasons],
    [Transportation_expense],
    [Distance_from_Residence_to_Work],
    [Service_time],
    [Age],
    [Work_load_Average_day],
    [Hit_target],
    [Disciplinary_failure],
    [Education],
    [Son],
    [Social_drinker],
    [Social_smoker],
    [Pet],
    [Weight],
    [Height],
    [Body_mass_index],
    [Absenteeism_time_in_hours],
    COUNT(*) as duplicate_count
FROM [Absenteeism_Main_Cleaned]
GROUP BY 
    [Reason_for_absence],
    [Month_of_absence],
    [Day_of_the_week],
    [Seasons],
    [Transportation_expense],
    [Distance_from_Residence_to_Work],
    [Service_time],
    [Age],
    [Work_load_Average_day],
    [Hit_target],
    [Disciplinary_failure],
    [Education],
    [Son],
    [Social_drinker],
    [Social_smoker],
    [Pet],
    [Weight],
    [Height],
    [Body_mass_index],
    [Absenteeism_time_in_hours]
HAVING COUNT(*) > 1;