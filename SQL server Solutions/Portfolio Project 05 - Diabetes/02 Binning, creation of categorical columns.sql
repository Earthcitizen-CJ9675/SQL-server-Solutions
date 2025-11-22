-- Create new table with category columns
SELECT 
    [gender],
    [age],
    [hypertension],
    [heart_disease],
    [smoking_history],
    [bmi],
    [HbA1c_level],
    [blood_glucose_level],
    [diabetes],
    
    -- Blood Glucose Category
    CASE 
        WHEN [blood_glucose_level] < 100 THEN 'Normal'
        WHEN [blood_glucose_level] >= 100 AND [blood_glucose_level] < 126 THEN 'Prediabetes'
        WHEN [blood_glucose_level] >= 126 THEN 'Diabetes'
        ELSE 'Unknown'
    END AS [blood_glucose_category],
    
    -- HbA1c Category
    CASE 
        WHEN [HbA1c_level] <= 4.6 THEN 'Super Optimal'
        WHEN [HbA1c_level] > 4.6 AND [HbA1c_level] <= 5.5 THEN 'Optimal'
        WHEN [HbA1c_level] > 5.5 AND [HbA1c_level] <= 6.5 THEN 'Normal'
        WHEN [HbA1c_level] > 6.5 AND [HbA1c_level] <= 7.5 THEN 'Pre-Diabetes'
        WHEN [HbA1c_level] > 7.5 AND [HbA1c_level] <= 8.5 THEN 'Diabetes'
        WHEN [HbA1c_level] > 8.5 AND [HbA1c_level] <= 9.5 THEN 'Dangerous'
        WHEN [HbA1c_level] > 9.5 AND [HbA1c_level] <= 11.5 THEN 'Deathly'
        WHEN [HbA1c_level] >= 11.6 THEN 'Suicidal'
        ELSE 'Unknown'
    END AS [HbA1c_category],
    
    -- BMI Category
    CASE 
        WHEN [bmi] < 18.5 THEN 'Underweight'
        WHEN [bmi] >= 18.5 AND [bmi] < 25 THEN 'Healthy'  
        WHEN [bmi] >= 25 AND [bmi] < 30 THEN 'Overweight' 
        WHEN [bmi] >= 30 AND [bmi] < 40 THEN 'Obese'      
        WHEN [bmi] >= 40 THEN 'Severely Obese'
        ELSE 'Unknown'
    END AS [bmi_category],
    
    -- Age Group
    CASE 
        WHEN [age] >= 0 AND [age] <= 9 THEN 'Child: 0-9'
        WHEN [age] >= 10 AND [age] <= 18 THEN 'Adolescent'
        WHEN [age] >= 19 AND [age] <= 35 THEN 'Young Adult'
        WHEN [age] >= 36 AND [age] <= 55 THEN 'Middle Adult'
        WHEN [age] >= 56 THEN 'Late Adult'
        ELSE 'Unknown'
    END AS [Age_Group]

INTO [dbo].[diabetes_cleaned_expanded]
FROM [dbo].[diabetes_duplicates_excluded];

-- Verify the new table was created and view sample data
SELECT TOP 10 * FROM [dbo].[diabetes_cleaned_expanded];

--Distinct Values
-- Distinct values for Age_Group
SELECT 
    'Age_Group' AS Column_Name,
    [Age_Group] AS Distinct_Value,
    COUNT(*) AS Count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [dbo].[diabetes_cleaned_expanded]) AS DECIMAL(5,2)) AS Percentage
FROM [dbo].[diabetes_cleaned_expanded]
GROUP BY [Age_Group]
ORDER BY 
    CASE [Age_Group]
        WHEN 'Child: 0-9' THEN 1
        WHEN 'Adolescent' THEN 2
        WHEN 'Young Adult' THEN 3
        WHEN 'Middle Adult' THEN 4
        WHEN 'Late Adult' THEN 5
        ELSE 6
    END;

    -- Distinct values for bmi_category
SELECT 
    'bmi_category' AS Column_Name,
    [bmi_category] AS Distinct_Value,
    COUNT(*) AS Count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [dbo].[diabetes_cleaned_expanded]) AS DECIMAL(5,2)) AS Percentage
FROM [dbo].[diabetes_cleaned_expanded]
GROUP BY [bmi_category]
ORDER BY 
    CASE [bmi_category]
        WHEN 'Underweight' THEN 1
        WHEN 'Healthy' THEN 2
        WHEN 'Overweight' THEN 3
        WHEN 'Obese' THEN 4
        WHEN 'Severely Obese' THEN 5
        ELSE 6
    END;

  -- Distinct values for HbA1c_category
SELECT 
    'HbA1c_category' AS Column_Name,
    [HbA1c_category] AS Distinct_Value,
    COUNT(*) AS Count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [dbo].[diabetes_cleaned_expanded]) AS DECIMAL(5,2)) AS Percentage
FROM [dbo].[diabetes_cleaned_expanded]
GROUP BY [HbA1c_category]
ORDER BY 
    CASE [HbA1c_category]
        WHEN 'Super Optimal' THEN 1
        WHEN 'Optimal' THEN 2
        WHEN 'Normal' THEN 3
        WHEN 'Pre-Diabetes' THEN 4
        WHEN 'Diabetes' THEN 5
        WHEN 'Dangerous' THEN 6
        WHEN 'Deathly' THEN 7
        WHEN 'Suicidal' THEN 8
        ELSE 9
    END;

-- Distinct values for blood_glucose_category
SELECT 
    'blood_glucose_category' AS Column_Name,
    [blood_glucose_category] AS Distinct_Value,
    COUNT(*) AS Count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [dbo].[diabetes_cleaned_expanded]) AS DECIMAL(5,2)) AS Percentage
FROM [dbo].[diabetes_cleaned_expanded]
GROUP BY [blood_glucose_category]
ORDER BY 
    CASE [blood_glucose_category]
        WHEN 'Normal' THEN 1
        WHEN 'Prediabetes' THEN 2
        WHEN 'Diabetes' THEN 3
        ELSE 4
    END;

-- Simple distinct values for each categorical column
SELECT DISTINCT [Age_Group] FROM [dbo].[diabetes_cleaned_expanded] ORDER BY [Age_Group];
SELECT DISTINCT [bmi_category] FROM [dbo].[diabetes_cleaned_expanded] ORDER BY [bmi_category];
SELECT DISTINCT [HbA1c_category] FROM [dbo].[diabetes_cleaned_expanded] ORDER BY [HbA1c_category];
SELECT DISTINCT [blood_glucose_category] FROM [dbo].[diabetes_cleaned_expanded] ORDER BY [blood_glucose_category];

-- Pivot Style Summary
-- Pivot style summary showing all categories at once
WITH CategorySummary AS (
    SELECT 
        [Age_Group],
        [bmi_category],
        [HbA1c_category],
        [blood_glucose_category]
    FROM [dbo].[diabetes_cleaned_expanded]
)
SELECT 
    'Age Groups' AS Category_Type,
    STRING_AGG([Age_Group], ', ') WITHIN GROUP (ORDER BY [Age_Group]) AS Distinct_Values
FROM (SELECT DISTINCT [Age_Group] FROM CategorySummary) AS AgeGroups

UNION ALL

SELECT 
    'BMI Categories',
    STRING_AGG([bmi_category], ', ') WITHIN GROUP (ORDER BY [bmi_category])
FROM (SELECT DISTINCT [bmi_category] FROM CategorySummary) AS BMICategories

UNION ALL

SELECT 
    'HbA1c Categories',
    STRING_AGG([HbA1c_category], ', ') WITHIN GROUP (ORDER BY [HbA1c_category])
FROM (SELECT DISTINCT [HbA1c_category] FROM CategorySummary) AS HbA1cCategories

UNION ALL

SELECT 
    'Blood Glucose Categories',
    STRING_AGG([blood_glucose_category], ', ') WITHIN GROUP (ORDER BY [blood_glucose_category])
FROM (SELECT DISTINCT [blood_glucose_category] FROM CategorySummary) AS BloodGlucoseCategories;

