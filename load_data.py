import pandas as pd
import sqlite3

df = pd.read_csv('Raw CSV File/online_retail_II.csv')
df.columns = ['Invoice', 'StockCode', 'Description', 'Quantity', 'InvoiceDate', 'Price', 'CustomerID', 'Country']

conn = sqlite3.connect('retail.db')
df.to_sql('raw_retail', conn, if_exists='replace', index=False)
conn.close()
print("Database created successfully!")