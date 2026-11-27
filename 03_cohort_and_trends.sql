-- Part A: Monthly Cohort Retention Analysis (Joins + Date Functions)
WITH customer_cohort AS (
    SELECT 
        CustomerID,
        strftime('%Y-%m', MIN(InvoiceDate)) AS CohortMonth
    FROM clean_retail
    GROUP BY CustomerID
),
cohort_activities AS (
    SELECT 
        c.CustomerID,
        c.CohortMonth,
        strftime('%Y-%m', r.InvoiceDate) AS OrderMonth,
        (CAST(strftime('%Y', r.InvoiceDate) AS INT) - CAST(substr(c.CohortMonth, 1, 4) AS INT)) * 12 +
        (CAST(strftime('%m', r.InvoiceDate) AS INT) - CAST(substr(c.CohortMonth, 6, 2) AS INT)) AS MonthIndex
    FROM customer_cohort c
    JOIN clean_retail r ON c.CustomerID = r.CustomerID
),
cohort_size AS (
    SELECT CohortMonth, COUNT(DISTINCT CustomerID) AS InitialCustomers
    FROM customer_cohort
    GROUP BY CohortMonth
)
SELECT 
    a.CohortMonth,
    s.InitialCustomers,
    a.MonthIndex,
    COUNT(DISTINCT a.CustomerID) AS ActiveCustomers,
    ROUND(COUNT(DISTINCT a.CustomerID) * 100.0 / s.InitialCustomers, 2) AS RetentionRatePct
FROM cohort_activities a
JOIN cohort_size s ON a.CohortMonth = s.CohortMonth
WHERE a.MonthIndex BETWEEN 0 AND 12
GROUP BY a.CohortMonth, a.MonthIndex
ORDER BY a.CohortMonth, a.MonthIndex;

-- Part B: Month-over-Month Revenue Growth (LAG Window Function)
WITH monthly_sales AS (
    SELECT 
        strftime('%Y-%m', InvoiceDate) AS SalesMonth,
        ROUND(SUM(TotalRevenue), 2) AS Revenue
    FROM clean_retail
    GROUP BY SalesMonth
)
SELECT 
    SalesMonth,
    Revenue,
    LAG(Revenue) OVER (ORDER BY SalesMonth) AS PrevMonthRevenue,
    ROUND((Revenue - LAG(Revenue) OVER (ORDER BY SalesMonth)) * 100.0 / 
          LAG(Revenue) OVER (ORDER BY SalesMonth), 2) AS MoM_Growth_Pct
FROM monthly_sales;

-- Part C: Top 3 Best-Selling Products per Country (RANK Window Function)
WITH product_sales AS (
    SELECT 
        Country,
        Description,
        SUM(Quantity) AS TotalUnitsSold,
        ROUND(SUM(TotalRevenue), 2) AS TotalRevenue,
        RANK() OVER (PARTITION BY Country ORDER BY SUM(TotalRevenue) DESC) AS SalesRank
    FROM clean_retail
    WHERE Country IN ('United Kingdom', 'EIRE', 'Netherlands', 'Germany', 'France')
    GROUP BY Country, Description
)
SELECT Country, SalesRank, Description, TotalUnitsSold, TotalRevenue
FROM product_sales
WHERE SalesRank <= 3;