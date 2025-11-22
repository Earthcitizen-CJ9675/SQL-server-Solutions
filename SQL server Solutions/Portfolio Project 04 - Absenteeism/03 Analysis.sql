-- 1. Basic Statistical Analysis
-- Overall absenteeism statistics
SELECT 
    COUNT(*) AS total_records,
    ROUND(AVG(CAST(Absenteeism_time_in_hours AS FLOAT)), 2) AS avg_absent_hours,
    ROUND(STDEV(CAST(Absenteeism_time_in_hours AS FLOAT)), 2) AS std_dev_hours,
    MIN(Absenteeism_time_in_hours) AS min_absent_hours,
    MAX(Absenteeism_time_in_hours) AS max_absent_hours,
    SUM(Absenteeism_time_in_hours) AS total_absent_hours
FROM Absenteeism_Master_Table;

-- 2. Absenteeism by Reason
-- Absenteeism analysis by reason
SELECT 
    Reason,
    Reason_for_absence,
    COUNT(*) AS occurrence_count,
    ROUND(AVG(CAST(Absenteeism_time_in_hours AS FLOAT)), 2) AS avg_hours_per_occurrence,
    SUM(Absenteeism_time_in_hours) AS total_hours,
    ROUND(CAST(COUNT(*) AS FLOAT) * 100.0 / (SELECT COUNT(*) FROM Absenteeism_Master_Table), 2) AS percentage_of_total
FROM Absenteeism_Master_Table
GROUP BY Reason, Reason_for_absence
ORDER BY total_hours DESC;

-- 3. Monthly Absenteeism Trends
-- Monthly analysis
SELECT 
    Month_of_absence,
    COUNT(*) AS absence_count,
    ROUND(AVG(CAST(Absenteeism_time_in_hours AS FLOAT)), 2) AS avg_hours,
    SUM(Absenteeism_time_in_hours) AS total_hours,
    ROUND(CAST(COUNT(*) AS FLOAT) * 100.0 / (SELECT COUNT(*) FROM Absenteeism_Master_Table), 2) AS monthly_percentage
FROM Absenteeism_Master_Table
WHERE Month_of_absence != 0  -- Excluding unknown months
GROUP BY Month_of_absence
ORDER BY Month_of_absence;

-- 4. Day of Week Analysis
-- Day of week analysis
SELECT 
    Day_of_the_week,
    COUNT(*) AS absence_count,
    ROUND(AVG(CAST(Absenteeism_time_in_hours AS FLOAT)), 2) AS avg_hours,
    SUM(Absenteeism_time_in_hours) AS total_hours,
    ROUND(CAST(COUNT(*) AS FLOAT) * 100.0 / (SELECT COUNT(*) FROM Absenteeism_Master_Table), 2) AS day_percentage
FROM Absenteeism_Master_Table
GROUP BY Day_of_the_week
ORDER BY Day_of_the_week;

-- 5. Seasonal Analysis
-- Seasonal patterns
SELECT 
    Seasons,
    COUNT(*) AS absence_count,
    ROUND(AVG(CAST(Absenteeism_time_in_hours AS FLOAT)), 2) AS avg_hours,
    SUM(Absenteeism_time_in_hours) AS total_hours,
    ROUND(CAST(COUNT(*) AS FLOAT) * 100.0 / (SELECT COUNT(*) FROM Absenteeism_Master_Table), 2) AS season_percentage
FROM Absenteeism_Master_Table
GROUP BY Seasons
ORDER BY Seasons;

-- 6. Demographic Analysis
-- Age and service time correlation
SELECT 
    CASE 
        WHEN Age BETWEEN 20 AND 29 THEN '20-29'
        WHEN Age BETWEEN 30 AND 39 THEN '30-39'
        WHEN Age BETWEEN 40 AND 49 THEN '40-49'
        WHEN Age >= 50 THEN '50+'
    END AS age_group,
    COUNT(*) AS absence_count,
    ROUND(AVG(CAST(Age AS FLOAT)), 2) AS avg_age,
    ROUND(AVG(CAST(Service_time AS FLOAT)), 2) AS avg_service_time,
    ROUND(AVG(CAST(Absenteeism_time_in_hours AS FLOAT)), 2) AS avg_absent_hours
FROM Absenteeism_Master_Table
GROUP BY CASE 
    WHEN Age BETWEEN 20 AND 29 THEN '20-29'
    WHEN Age BETWEEN 30 AND 39 THEN '30-39'
    WHEN Age BETWEEN 40 AND 49 THEN '40-49'
    WHEN Age >= 50 THEN '50+'
END
ORDER BY age_group;

-- 7. Lifestyle Factors Analysis
-- Lifestyle factors impact
SELECT 
    Social_drinker,
    Social_smoker,
    Disciplinary_failure,
    COUNT(*) AS employee_count,
    ROUND(AVG(CAST(Absenteeism_time_in_hours AS FLOAT)), 2) AS avg_absent_hours,
    ROUND(CAST(COUNT(*) AS FLOAT) * 100.0 / (SELECT COUNT(*) FROM Absenteeism_Master_Table), 2) AS percentage
FROM Absenteeism_Master_Table
GROUP BY Social_drinker, Social_smoker, Disciplinary_failure
ORDER BY avg_absent_hours DESC;

-- 8. Transportation and Distance Impact
-- Transportation and distance analysis
SELECT 
    CASE 
        WHEN Transportation_expense <= 200 THEN 'Low (<=200)'
        WHEN Transportation_expense <= 250 THEN 'Medium (201-250)'
        ELSE 'High (>250)'
    END AS transport_cost_group,
    CASE 
        WHEN Distance_from_Residence_to_Work <= 20 THEN 'Short (<=20 km)'
        WHEN Distance_from_Residence_to_Work <= 40 THEN 'Medium (21-40 km)'
        ELSE 'Long (>40 km)'
    END AS distance_group,
    COUNT(*) AS absence_count,
    ROUND(AVG(CAST(Transportation_expense AS FLOAT)), 2) AS avg_transport_cost,
    ROUND(AVG(CAST(Distance_from_Residence_to_Work AS FLOAT)), 2) AS avg_distance,
    ROUND(AVG(CAST(Absenteeism_time_in_hours AS FLOAT)), 2) AS avg_absent_hours
FROM Absenteeism_Master_Table
GROUP BY 
    CASE 
        WHEN Transportation_expense <= 200 THEN 'Low (<=200)'
        WHEN Transportation_expense <= 250 THEN 'Medium (201-250)'
        ELSE 'High (>250)'
    END,
    CASE 
        WHEN Distance_from_Residence_to_Work <= 20 THEN 'Short (<=20 km)'
        WHEN Distance_from_Residence_to_Work <= 40 THEN 'Medium (21-40 km)'
        ELSE 'Long (>40 km)'
    END
ORDER BY avg_absent_hours DESC;

-- 9. Work Performance Correlation
-- Work performance and absenteeism
SELECT 
    CASE 
        WHEN Hit_target >= 95 THEN 'High (95-100)'
        WHEN Hit_target >= 90 THEN 'Medium (90-94)'
        ELSE 'Low (<90)'
    END AS performance_group,
    COUNT(*) AS absence_count,
    ROUND(AVG(CAST(Hit_target AS FLOAT)), 2) AS avg_hit_target,
    ROUND(AVG(CAST(Work_load_Average_day AS FLOAT)), 2) AS avg_workload,
    ROUND(AVG(CAST(Absenteeism_time_in_hours AS FLOAT)), 2) AS avg_absent_hours
FROM Absenteeism_Master_Table
GROUP BY CASE 
    WHEN Hit_target >= 95 THEN 'High (95-100)'
    WHEN Hit_target >= 90 THEN 'Medium (90-94)'
    ELSE 'Low (<90)'
END
ORDER BY avg_absent_hours DESC;