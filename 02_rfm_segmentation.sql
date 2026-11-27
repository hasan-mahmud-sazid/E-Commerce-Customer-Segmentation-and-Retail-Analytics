WITH rfm_base AS (
    SELECT 
        CustomerID,
        CAST(julianday('2011-12-10') - julianday(MAX(InvoiceDate)) AS INT) AS Recency,
        COUNT(DISTINCT Invoice) AS Frequency,
        ROUND(SUM(TotalRevenue), 2) AS Monetary
    FROM clean_retail
    GROUP BY CustomerID
),
rfm_scores AS (
    SELECT 
        CustomerID,
        Recency,
        Frequency,
        Monetary,
        NTILE(5) OVER (ORDER BY Recency DESC) AS R_Score,
        NTILE(5) OVER (ORDER BY Frequency ASC) AS F_Score,
        NTILE(5) OVER (ORDER BY Monetary ASC) AS M_Score
    FROM rfm_base
),
rfm_segments AS (
    SELECT *,
        CASE 
            WHEN R_Score >= 4 AND F_Score >= 4 AND M_Score >= 4 THEN 'Champions'
            WHEN R_Score >= 3 AND F_Score >= 3 THEN 'Loyal Customers'
            WHEN R_Score >= 4 AND F_Score <= 2 THEN 'New / Promising'
            WHEN R_Score <= 2 AND F_Score >= 3 THEN 'At-Risk'
            ELSE 'Hibernating / Lost'
        END AS Segment
    FROM rfm_scores
)
SELECT 
    Segment,
    COUNT(CustomerID) AS Total_Customers,
    ROUND(AVG(Recency), 1) AS Avg_Recency_Days,
    ROUND(AVG(Frequency), 1) AS Avg_Orders,
    ROUND(SUM(Monetary), 2) AS Total_Segment_Revenue
FROM rfm_segments
GROUP BY Segment
ORDER BY Total_Segment_Revenue DESC;