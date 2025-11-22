
-- Analysis of Merge Opportunities:
"
1. Airline Operations Table - Merge `Airline_port_country` with `cleaned_International_Miles` and `cleaned_Total_Operating_Fleet`
2. Complete Airline Profile Table - Merge everything with `Order_Cost_expanded`
"
-- 1. Airline Operations Table (Merging port country, miles, and fleet data)
-- Create comprehensive operations table
SELECT 
    apc.[Date],
    apc.[Year],
    apc.[Month_num],
    apc.[Airline],
    apc.[Flight_num],
    apc.[Port_Country],
    apc.[Passengers_In],
    apc.[Passengers_Out],
    apc.[Freight_In_tonnes],
    apc.[Freight_Out_tonnes],
    apc.[Mail_In_tonnes],
    apc.[Mail_Out_tonnes],
    cim.[cleaned_Miles],
    ctof.[cleaned_Total_Operating_Fleet],
    ctof.[Dates] AS Fleet_Date
INTO dbo.Airline_Operations_Complete
FROM [dbo].[Airline_port_country] apc
LEFT JOIN [dbo].[cleaned_International_Miles] cim 
    ON apc.[Flight_num] = cim.[FlightNum] 
    AND apc.[Year] = cim.[Year]
    AND apc.[Airline] = cim.[Airline]
LEFT JOIN [dbo].[cleaned_Total_Operating_Fleet] ctof 
    ON apc.[Flight_num] = ctof.[FlightNum] 
    AND apc.[Year] = ctof.[Year]
    AND apc.[Airline] = ctof.[Airline];

-- 2. Complete Airline Master Table (All tables merged)
-- Create master airline table with all information
SELECT 
    -- From Airline_port_country (operational data)
    apc.[Date],
    apc.[Year],
    apc.[Month_num],
    apc.[Port_Country],
    apc.[Passengers_In],
    apc.[Passengers_Out],
    apc.[Freight_In_tonnes],
    apc.[Freight_Out_tonnes],
    apc.[Mail_In_tonnes],
    apc.[Mail_Out_tonnes],
    
    -- From cleaned_International_Miles
    cim.[cleaned_Miles],
    
    -- From cleaned_Total_Operating_Fleet
    ctof.[cleaned_Total_Operating_Fleet],
    
    -- From Order_Cost_expanded (financial and aircraft data)
    oce.[Current],
    oce.[Future],
    oce.[Historic],
    oce.[Total],
    oce.[Orders],
    oce.[Unit_Cost],
    oce.[Total_Cost_Current],
    oce.[Average_Age],
    oce.[Aircraft_ID],
    oce.[Aircraft_Type],
    oce.[Parent_Airline],
    
    -- Common identifiers
    COALESCE(apc.[Airline], cim.[Airline], ctof.[Airline], oce.[Airline]) AS Airline,
    COALESCE(apc.[Flight_num], cim.[FlightNum], ctof.[FlightNum], oce.[FlightNum]) AS FlightNum
    
INTO dbo.Airline_Master_Complete
FROM [dbo].[Airline_port_country] apc
FULL OUTER JOIN [dbo].[cleaned_International_Miles] cim 
    ON apc.[Flight_num] = cim.[FlightNum] 
    AND apc.[Year] = cim.[Year]
    AND apc.[Airline] = cim.[Airline]
FULL OUTER JOIN [dbo].[cleaned_Total_Operating_Fleet] ctof 
    ON COALESCE(apc.[Flight_num], cim.[FlightNum]) = ctof.[FlightNum] 
    AND COALESCE(apc.[Year], cim.[Year]) = ctof.[Year]
    AND COALESCE(apc.[Airline], cim.[Airline]) = ctof.[Airline]
FULL OUTER JOIN [dbo].[Order_Cost_expanded] oce 
    ON COALESCE(apc.[Flight_num], cim.[FlightNum], ctof.[FlightNum]) = oce.[FlightNum];

-- 3. Yearly Airline Summary Table
-- Create yearly summary table
SELECT 
    COALESCE(apc.[Year], cim.[Year], ctof.[Year]) AS Year,
    COALESCE(apc.[Airline], cim.[Airline], ctof.[Airline], oce.[Airline]) AS Airline,
    COALESCE(apc.[Flight_num], cim.[FlightNum], ctof.[FlightNum], oce.[FlightNum]) AS FlightNum,
    
    -- Operational aggregates
    SUM(apc.[Passengers_In] + apc.[Passengers_Out]) AS Total_Passengers,
    SUM(apc.[Freight_In_tonnes] + apc.[Freight_Out_tonnes]) AS Total_Freight_tonnes,
    SUM(apc.[Mail_In_tonnes] + apc.[Mail_Out_tonnes]) AS Total_Mail_tonnes,
    COUNT(DISTINCT apc.[Port_Country]) AS Countries_Served,
    
    -- Fleet and distance data
    AVG(ctof.[cleaned_Total_Operating_Fleet]) AS Avg_Operating_Fleet,
    AVG(cim.[cleaned_Miles]) AS Avg_International_Miles,
    
    -- Financial data
    AVG(oce.[Total_Cost_Current]) AS Avg_Total_Cost,
    AVG(oce.[Average_Age]) AS Avg_Fleet_Age,
    SUM(oce.[Orders]) AS Total_Orders
    
INTO dbo.Airline_Yearly_Summary
FROM [dbo].[Airline_port_country] apc
FULL OUTER JOIN [dbo].[cleaned_International_Miles] cim 
    ON apc.[Flight_num] = cim.[FlightNum] AND apc.[Year] = cim.[Year]
FULL OUTER JOIN [dbo].[cleaned_Total_Operating_Fleet] ctof 
    ON COALESCE(apc.[Flight_num], cim.[FlightNum]) = ctof.[FlightNum] 
    AND COALESCE(apc.[Year], cim.[Year]) = ctof.[Year]
FULL OUTER JOIN [dbo].[Order_Cost_expanded] oce 
    ON COALESCE(apc.[Flight_num], cim.[FlightNum], ctof.[FlightNum]) = oce.[FlightNum]
GROUP BY 
    COALESCE(apc.[Year], cim.[Year], ctof.[Year]),
    COALESCE(apc.[Airline], cim.[Airline], ctof.[Airline], oce.[Airline]),
    COALESCE(apc.[Flight_num], cim.[FlightNum], ctof.[FlightNum], oce.[FlightNum]);