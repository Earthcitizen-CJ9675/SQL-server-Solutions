-- Analysis Pivot Tables
-- [population_M] of [country_region] by [year]
SELECT 
    [country_region],
    [classification],
    [2010],
    [2015],
    [2020],
    [2022],
    [2024]
FROM 
(
    SELECT 
        [country_region],
        [classification],
        [year],
        [population_M]
    FROM [dbo].[pop_fertil_cleaned_nulls_filled]
) AS SourceTable
PIVOT
(
    MAX([population_M])
    FOR [year] IN ([2010], [2015], [2020], [2022], [2024])
) AS PivotTable
ORDER BY [country_region];

-- Population Growth
SELECT 
    [country_region],
    [2010],
    [2015],
    [2020],
    [2022],
    [2024],
    ([2024] - [2010]) AS population_growth_2010_to_2024,
    ROUND((([2024] - [2010]) / NULLIF([2010], 0)) * 100, 2) AS growth_percentage
FROM 
(
    SELECT 
        [country_region],
        [year],
        [population_M]
    FROM [dbo].[pop_fertil_cleaned_nulls_filled]
) AS SourceTable
PIVOT
(
    MAX([population_M])
    FOR [year] IN ([2010], [2015], [2020], [2022], [2024])
) AS PivotTable
ORDER BY [country_region] ASC;



-- Temporal Analysis

-- Population Trends Over Time
-- Global population growth
SELECT year, round(SUM(population_M), 0) as global_population
FROM [dbo].[pop_fertil_cleaned_nulls_filled]
WHERE classification = 'Country'
GROUP BY year
ORDER BY year;

-- Life Expectancy Evolution
-- Life expectancy trends by year
SELECT year,
       round(AVG(life_expectancy_both_sexes_years), 0) as avg_life_expectancy,
       round(AVG(life_expectancy_females_years), 0) as avg_female_life_expectancy,
       round(AVG(life_expectancy_males_years), 0) as avg_male_life_expectancy
FROM [dbo].[pop_fertil_cleaned_nulls_filled]
WHERE classification = 'Country'
GROUP BY year
ORDER BY year;

-- Geographical Analysis

-- Regional Comparisons
-- Compare continents vs countries on key metrics (2024)
SELECT classification, country_region,
       round(AVG(life_expectancy_both_sexes_years),0) as life_expectancy,
       round(AVG(fertility_rate_child_per_woman),0) as fertility_rate,
       round(AVG(_60plus_yo_percentage),0) as elderly_percentage
FROM [dbo].[pop_fertil_cleaned_nulls_filled]
WHERE year = 2024
GROUP BY classification, country_region
ORDER BY classification, life_expectancy DESC;

-- Population Density Analysis
-- Most and least densely populated countries
SELECT TOP 10 country_region, round(population_density,2) as population_density, round(population_M,2) as population_M
FROM [dbo].[pop_fertil_cleaned_nulls_filled]
WHERE year = 2024 AND classification = 'Country'
ORDER BY population_density DESC;

SELECT TOP 10 country_region, round(population_density,2) as population_density, round(population_M,2) as population_M
FROM [dbo].[pop_fertil_cleaned_nulls_filled]
WHERE year = 2024 AND classification = 'Country' AND population_density > 0
ORDER BY population_density ASC;

-- Demographic Analysis

-- Age Structure Analysis
-- Countries with youngest and oldest populations
SELECT TOP 10 country_region, 
       round(_0_to_14_yo_percentage,1) as youth_percentage,
       round(_60plus_yo_percentage,1) as elderly_percentage,
       round(fertility_rate_child_per_woman,1) as fertility_rate
FROM [dbo].[pop_fertil_cleaned_nulls_filled]
WHERE year = 2024 AND classification = 'Country'
ORDER BY _0_to_14_yo_percentage DESC;

SELECT TOP 10 country_region, 
       round(_0_to_14_yo_percentage,1) as youth_percentage,
       round(_60plus_yo_percentage,1) as elderly_percentage,
       round(fertility_rate_child_per_woman,1) as fertility_rate
FROM [dbo].[pop_fertil_cleaned_nulls_filled]
WHERE year = 2024 AND classification = 'Country'
ORDER BY _60plus_yo_percentage DESC;

-- Gender Distribution Analysis
-- Gender ratio analysis
SELECT country_region, round(males_ratio_per_100_females,0) as males_per_100_females,
       round(population_males_M,2) as [male_population(M)], round(population_females_M,2) as [femal_populaion(M)]
FROM [dbo].[pop_fertil_cleaned_nulls_filled]
WHERE year = 2024 AND classification = 'Country'
ORDER BY ABS(males_ratio_per_100_females - 100) DESC;

-- Health Indicators Correlation Analysis

-- Fertility vs Development Indicators
-- Fertility rate correlations with other metrics
SELECT country_region,
       round(fertility_rate_child_per_woman,0) as fertility_rate,
       round(life_expectancy_both_sexes_years,0) as life_expectancy,
       round(under_five_mortality_per_1_000_live_births/1000*100,1) as [child_mortality_rate(%)],
       round(_0_to_14_yo_percentage,1) as [children_population(%)]
FROM [dbo].[pop_fertil_cleaned_nulls_filled]
WHERE year = 2024 AND classification = 'Country'
ORDER BY fertility_rate_child_per_woman DESC;

-- Mortality Analysis
-- Maternal and child mortality relationships
SELECT country_region,
       round(maternal_mortality_deaths_per_100_000/100000*100,3) as [maternal_mortality_rate(%)],
       round(under_five_mortality_per_1_000_live_births/1000*100,1) as [child_mortality_rate(%)],
       round(life_expectancy_both_sexes_years,0) as life_expectancy
FROM [dbo].[pop_fertil_cleaned_nulls_filled]
WHERE year = 2024 AND classification = 'Country'
ORDER BY maternal_mortality_deaths_per_100_000 DESC;

-- Growth Rate Analysis*

-- Population growth rate analysis
SELECT country_region,
       round(annual_population_rate_percent,1) as [annual_population_rate(%)],
       round(fertility_rate_child_per_woman,0) as fertility_rate,
       round(_0_to_14_yo_percentage,1) as [children_population(%)]
FROM [dbo].[pop_fertil_cleaned_nulls_filled]
WHERE year = 2024 AND classification = 'Country'
ORDER BY annual_population_rate_percent DESC;

-- Outlier Detection

-- Identify outliers in key metrics
SELECT country_region, year,
       round(life_expectancy_both_sexes_years,0) as life_expectancy,
       round(fertility_rate_child_per_woman,0) as fertility_rate,
       round(population_density,1) as population_density
FROM [dbo].[pop_fertil_cleaned_nulls_filled]
WHERE classification = 'Country'
  AND (life_expectancy_both_sexes_years < 50 OR life_expectancy_both_sexes_years > 85
       OR fertility_rate_child_per_woman > 6
       OR population_density > 1000);