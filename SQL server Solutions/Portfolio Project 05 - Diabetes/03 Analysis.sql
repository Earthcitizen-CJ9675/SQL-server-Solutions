-- =============================================
-- COMPREHENSIVE EXPLORATORY DATA ANALYSIS
-- =============================================

-- DEMOGRAPHIC ANALYSIS
-- Gender distribution
SELECT 
    gender,
    COUNT(*) AS count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]) AS DECIMAL(5,2)) AS percentage,
    AVG(CAST(hypertension AS INT)) * 100 AS hypertension_rate,
    AVG(CAST(heart_disease AS INT)) * 100 AS heart_disease_rate
FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]
GROUP BY gender
ORDER BY count DESC;

-- AGE ANALYSIS
-- Age group distribution with health metrics
SELECT 
    Age_Group,
    COUNT(*) AS count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]) AS DECIMAL(5,2)) AS percentage,
    round(AVG(age),0) AS avg_age,
    SUM(CAST(hypertension AS INT)) AS hypertension_cases,
    CAST(SUM(CAST(hypertension AS INT)) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS hypertension_rate,
    SUM(CAST(heart_disease AS INT)) AS heart_disease_cases,
    CAST(SUM(CAST(heart_disease AS INT)) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS heart_disease_rate,
    round(AVG(bmi),1) AS avg_bmi,
    round(AVG(HbA1c_level),1) AS avg_hba1c,
    round(AVG(CAST(blood_glucose_level AS FLOAT)), 0) AS avg_glucose
FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]
GROUP BY Age_Group
ORDER BY 
    CASE Age_Group
        WHEN 'Child: 0-9' THEN 1
        WHEN 'Adolescent' THEN 2
        WHEN 'Young Adult' THEN 3
        WHEN 'Middle Adult' THEN 4
        WHEN 'Late Adult' THEN 5
        ELSE 6
    END;

-- BMI CATEGORY ANALYSIS
SELECT 
    bmi_category,
    COUNT(*) AS count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]) AS DECIMAL(5,2)) AS percentage,
    round(AVG(bmi),1) AS avg_bmi,
    SUM(CAST(hypertension AS INT)) AS hypertension_cases,
    CAST(SUM(CAST(hypertension AS INT)) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS hypertension_rate,
    SUM(CAST(heart_disease AS INT)) AS heart_disease_cases,
    CAST(SUM(CAST(heart_disease AS INT)) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS heart_disease_rate,
    round(AVG(HbA1c_level),1) AS avg_hba1c,
    round(AVG(CAST(blood_glucose_level AS FLOAT)),1) AS avg_glucose
FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]
GROUP BY bmi_category
ORDER BY 
    CASE bmi_category
        WHEN 'Underweight' THEN 1
        WHEN 'Healthy' THEN 2
        WHEN 'Overweight' THEN 3
        WHEN 'Obese' THEN 4
        WHEN 'Severely Obese' THEN 5
        ELSE 6
    END;

-- BLOOD GLUCOSE CATEGORY ANALYSIS
SELECT 
    blood_glucose_category,
    COUNT(*) AS count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]) AS DECIMAL(5,2)) AS percentage,
    round(AVG(CAST(blood_glucose_level AS FLOAT)),1) AS avg_glucose,
    round(AVG(HbA1c_level),1) AS avg_hba1c,
    round(AVG(bmi),1) AS avg_bmi,
    SUM(CAST(hypertension AS INT)) AS hypertension_cases,
    CAST(SUM(CAST(hypertension AS INT)) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS hypertension_rate,
    SUM(CAST(heart_disease AS INT)) AS heart_disease_cases,
    CAST(SUM(CAST(heart_disease AS INT)) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS heart_disease_rate
FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]
GROUP BY blood_glucose_category
ORDER BY 
    CASE blood_glucose_category
        WHEN 'Normal' THEN 1
        WHEN 'Prediabetes' THEN 2
        WHEN 'Diabetes' THEN 3
        ELSE 4
    END;

-- 7. HbA1c CATEGORY ANALYSIS
SELECT 
    HbA1c_category,
    COUNT(*) AS count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]) AS DECIMAL(5,2)) AS percentage,
    round(AVG(HbA1c_level),1) AS avg_hba1c,
    round(AVG(CAST(blood_glucose_level AS FLOAT)),1) AS avg_glucose,
    round(AVG(bmi),1) AS avg_bmi,
    round(AVG(age),0) AS avg_age
FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]
GROUP BY HbA1c_category
ORDER BY 
    CASE HbA1c_category
        WHEN 'Super Optimal' THEN 1
        WHEN 'Optimal' THEN 2
        WHEN 'Normal' THEN 3
        WHEN 'Pre-Diabetes' THEN 4
        WHEN 'Diabetes' THEN 5
        WHEN 'Dangerous' THEN 6
        ELSE 7
    END;

-- CORRELATION ANALYSIS BETWEEN NUMERIC VARIABLES
SELECT 
    'Age vs BMI' AS correlation_pair,
    CAST((AVG(age * bmi) - AVG(age) * AVG(bmi)) / (STDEV(age) * STDEV(bmi)) AS DECIMAL(5,3)) AS correlation_coefficient
FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]
UNION ALL
SELECT 
    'Age vs HbA1c',
    CAST((AVG(age * HbA1c_level) - AVG(age) * AVG(HbA1c_level)) / (STDEV(age) * STDEV(HbA1c_level)) AS DECIMAL(5,3))
FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]
UNION ALL
SELECT 
    'BMI vs HbA1c',
    CAST((AVG(bmi * HbA1c_level) - AVG(bmi) * AVG(HbA1c_level)) / (STDEV(bmi) * STDEV(HbA1c_level)) AS DECIMAL(5,3))
FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]
UNION ALL
SELECT 
    'BMI vs Blood Glucose',
    CAST((AVG(bmi * blood_glucose_level) - AVG(bmi) * AVG(blood_glucose_level)) / (STDEV(bmi) * STDEV(blood_glucose_level)) AS DECIMAL(5,3))
FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded];

-- HEALTH CONDITIONS BY DEMOGRAPHICS
-- Hypertension and heart disease prevalence by age group and gender
SELECT 
    Age_Group,
    gender,
    COUNT(*) AS total_count,
    SUM(CAST(hypertension AS INT)) AS hypertension_cases,
    CAST(SUM(CAST(hypertension AS INT)) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS hypertension_percentage,
    SUM(CAST(heart_disease AS INT)) AS heart_disease_cases,
    CAST(SUM(CAST(heart_disease AS INT)) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS heart_disease_percentage
FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]
GROUP BY Age_Group, gender
ORDER BY Age_Group, gender;

-- OUTLIER DETECTION IN NUMERIC VARIABLES
WITH OutlierStats AS (
    SELECT 
        AVG(age) AS avg_age,
        STDEV(age) AS std_age,
        AVG(bmi) AS avg_bmi,
        STDEV(bmi) AS std_bmi,
        AVG(HbA1c_level) AS avg_hba1c,
        STDEV(HbA1c_level) AS std_hba1c,
        AVG(blood_glucose_level) AS avg_glucose,
        STDEV(blood_glucose_level) AS std_glucose
    FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]
)
SELECT 
    'Age' AS variable,
    COUNT(*) AS outlier_count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]) AS DECIMAL(5,2)) AS percentage
FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded] t, OutlierStats s
WHERE t.age > s.avg_age + 3 * s.std_age OR t.age < s.avg_age - 3 * s.std_age
UNION ALL
SELECT 
    'BMI',
    COUNT(*),
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]) AS DECIMAL(5,2))
FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded] t, OutlierStats s
WHERE t.bmi > s.avg_bmi + 3 * s.std_bmi OR t.bmi < s.avg_bmi - 3 * s.std_bmi
UNION ALL
SELECT 
    'HbA1c',
    COUNT(*),
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]) AS DECIMAL(5,2))
FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded] t, OutlierStats s
WHERE t.HbA1c_level > s.avg_hba1c + 3 * s.std_hba1c OR t.HbA1c_level < s.avg_hba1c - 3 * s.std_hba1c
UNION ALL
SELECT 
    'Blood Glucose',
    COUNT(*),
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]) AS DECIMAL(5,2))
FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded] t, OutlierStats s
WHERE t.blood_glucose_level > s.avg_glucose + 3 * s.std_glucose OR t.blood_glucose_level < s.avg_glucose - 3 * s.std_glucose;

-- RISK FACTOR COMBINATIONS
SELECT 
    hypertension,
    heart_disease,
    COUNT(*) AS count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]) AS DECIMAL(5,2)) AS percentage,
    round(AVG(bmi),1) AS avg_bmi,
    round(AVG(HbA1c_level),1) AS avg_hba1c,
    round(AVG(CAST(blood_glucose_level AS FLOAT)),1) AS avg_glucose
FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]
GROUP BY hypertension, heart_disease
ORDER BY hypertension, heart_disease;

-- Smoking Habit within Age Group
-- Enhanced version with total per age group and sorted presentation
WITH SmokingByAge AS (
    SELECT 
        Age_Group,
        smoking_history,
        COUNT(*) AS frequency,
        CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY Age_Group) AS DECIMAL(5,2)) AS percentage_within_age_group,
        SUM(COUNT(*)) OVER (PARTITION BY Age_Group) AS total_in_age_group
    FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]
    GROUP BY Age_Group, smoking_history
)
SELECT 
    Age_Group,
    smoking_history,
    frequency,
    percentage_within_age_group,
    total_in_age_group
FROM SmokingByAge
ORDER BY 
    CASE Age_Group
        WHEN 'Child: 0-9' THEN 1
        WHEN 'Adolescent' THEN 2
        WHEN 'Young Adult' THEN 3
        WHEN 'Middle Adult' THEN 4
        WHEN 'Late Adult' THEN 5
        ELSE 6
    END,
    frequency DESC;

-- Age distribution for current smokers
SELECT 
    round(age,2) as Age,
    COUNT(*) AS frequency
FROM [Health01_Diabetes].[dbo].[diabetes_cleaned_expanded]
WHERE smoking_history = 'current'
GROUP BY age
ORDER BY age;