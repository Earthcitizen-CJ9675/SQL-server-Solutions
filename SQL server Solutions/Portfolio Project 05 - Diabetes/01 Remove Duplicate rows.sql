-- Remove all duplicate rows using DISTINCT
SELECT DISTINCT 
    age,
    gender,
    hypertension,
    heart_disease,
    smoking_history,
    bmi,
    HbA1c_level,
    blood_glucose_level,
    diabetes
FROM [dbo].[diabetes]
ORDER BY age, gender, diabetes;

-- Alternative
-- Remove duplicates using GROUP BY
SELECT 
    gender,
    age,
    hypertension,
    heart_disease,
    smoking_history,
    bmi,
    HbA1c_level,
    blood_glucose_level,
    diabetes
FROM [dbo].[diabetes]
GROUP BY 
    gender,
    age,
    hypertension,
    heart_disease,
    smoking_history,
    bmi,
    HbA1c_level,
    blood_glucose_level,
    diabetes
ORDER BY gender, age, diabetes;

-- Create a new table without duplicates
SELECT DISTINCT 
    gender,
    age,
    hypertension,
    heart_disease,
    smoking_history,
    bmi,
    HbA1c_level,
    blood_glucose_level,
    diabetes
INTO [dbo].[diabetes_duplicates_excluded]
FROM [dbo].[diabetes]
ORDER BY gender, age, diabetes;

-- query the new table
SELECT * FROM [dbo].[diabetes_duplicates_excluded]
ORDER BY gender, age, diabetes;