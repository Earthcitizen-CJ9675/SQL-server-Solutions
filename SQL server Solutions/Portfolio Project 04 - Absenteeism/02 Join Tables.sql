-- Create a new enriched table with all joined data
SELECT 
    amc.*,
    c.[comp_hr],
    r.[Reason]
INTO [Absenteeism_Master_Table]
FROM [Absenteeism01].[dbo].[Absenteeism_Main_Cleaned] amc
LEFT JOIN [Absenteeism01].[dbo].[compensation] c 
    ON amc.[ID] = c.[ID]
LEFT JOIN [Absenteeism01].[dbo].[Reasons] r 
    ON amc.[Reason_for_absence] = r.[Number];

-- Add primary key constraint to the new table
ALTER TABLE [Absenteeism_Master_Table] 
ADD CONSTRAINT PK_Absenteeism_Enriched_ID PRIMARY KEY ([ID]);








-- Alternative approach
-- add columns directly to the existing Absenteeism_Main_Cleaned table
-- First, add new columns to the existing table
ALTER TABLE [Absenteeism01].[dbo].[Absenteeism_Main_Cleaned]
ADD [comp_hr] DECIMAL(10,2),
    [Reason_Description] VARCHAR(255);

-- Then update the table with the joined data
UPDATE amc
SET 
    amc.[comp_hr] = c.[comp_hr],
    amc.[Reason_Description] = r.[Reason]
FROM [Absenteeism01].[dbo].[Absenteeism_Main_Cleaned] amc
LEFT JOIN [Absenteeism01].[dbo].[compensation] c 
    ON amc.[ID] = c.[ID]
LEFT JOIN [Absenteeism01].[dbo].[Reasons] r 
    ON amc.[Reason_for_absence] = r.[Number];