# E-Commerce Customer Segmentation and Sales Analysis

This project uses Python, SQLite, and SQL to prepare Online Retail II transaction data and analyze customer segments, retention, revenue trends, and popular products.

## Project workflow

1. Load the CSV data into `retail.db`:

   ```bash
   pip install pandas
   python load_data.py
   ```

   The loader reads `Raw CSV File/online_retail_II.csv` and creates the `raw_retail` table.

2. Run `01_data_cleaning.sql` against `retail.db` to create `clean_retail`. It removes duplicate rows, records without a customer ID, cancellations, and rows with non-positive quantity or price. It also trims product descriptions and calculates `TotalRevenue` as `Quantity * Price`.

3. Run the analysis queries against the same database:
   - `02_rfm_segmentation.sql` groups customers into RFM segments: Champions, Loyal Customers, New / Promising, At-Risk, and Hibernating / Lost.
   - `03_cohort_and_trends.sql` contains monthly cohort retention, month-over-month revenue growth, and top-product analyses for selected countries.

The SQL files contain queries rather than export steps. Run each query in a SQLite client (for example, DB Browser for SQLite) and export or capture the result if you want to save it separately.

## Sample output: top products by country

The screenshot below shows the top three products by revenue for each of the five countries selected in Part C of `03_cohort_and_trends.sql`. `TotalUnitsSold` is the summed quantity, and `TotalRevenue` is the summed transaction revenue.

![Top products by country query output](image.png)

| Country | Rank | Product | Units sold | Revenue |
|---|---:|---|---:|---:|
| EIRE | 1 | Manual | 24 | 19558.11 |
| EIRE | 2 | REGENCY CAKESTAND 3 TIER | 1279 | 14636.85 |
| EIRE | 3 | CARRIAGE | 180 | 8975.00 |
| France | 1 | POSTAGE | 1304 | 24400.00 |
| France | 2 | Manual | 9 | 14513.07 |
| France | 3 | RABBIT NIGHT LIGHT | 4000 | 7234.24 |
| Germany | 1 | POSTAGE | 2051 | 38529.20 |
| Germany | 2 | REGENCY CAKESTAND 3 TIER | 1214 | 13548.90 |
| Germany | 3 | ROUND SNACK BOXES SET OF4 WOODLAND | 2680 | 7637.20 |
| Netherlands | 1 | ROUND SNACK BOXES SET OF4 WOODLAND | 5210 | 13315.10 |
| Netherlands | 2 | WHITE HANGING HEART T-LIGHT HOLDER | 4270 | 10932.50 |
| Netherlands | 3 | DOLLY GIRL LUNCH BOX | 6522 | 10797.90 |
| United Kingdom | 1 | WHITE HANGING HEART T-LIGHT HOLDER | 84446 | 227810.16 |
| United Kingdom | 2 | REGENCY CAKESTAND 3 TIER | 19584 | 225862.45 |
| United Kingdom | 3 | PAPER CRAFT, LITTLE BIRDIE | 80995 | 168469.60 |

In this result, the United Kingdom has the largest product revenues among the displayed countries. `RANK()` ranks products within each country by revenue; ties can result in more than three rows for a country.
