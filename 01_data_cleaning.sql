DROP TABLE IF EXISTS clean_retail;

CREATE TABLE clean_retail AS
SELECT DISTINCT
    Invoice,
    StockCode,
    TRIM(Description) AS Description,
    Quantity,
    InvoiceDate,
    Price,
    ROUND(Quantity * Price, 2) AS TotalRevenue,
    CAST(CustomerID AS INT) AS CustomerID,
    Country
FROM raw_retail
WHERE CustomerID IS NOT NULL
  AND Invoice NOT LIKE 'C%'
  AND Quantity > 0
  AND Price > 0;