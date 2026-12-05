-- Monthly gross sales in GBP. Run against the original combined retail_transactions.
-- Only 1–9 Dec 2010 appears twice in full. Each group of 2n identical
-- lines there contributes n lines. Outside that window every copy counts.
WITH numbered AS (
    SELECT invoice, invoice_date, quantity, price,
           ROW_NUMBER() OVER (
               PARTITION BY invoice, stock_code, description, quantity,
                            invoice_date, price, customer_id, country
               ORDER BY invoice_date
           ) AS copy_number
    FROM retail_transactions
    WHERE quantity > 0 AND price > 0
      AND invoice NOT LIKE 'C%'
      AND description IS DISTINCT FROM 'Adjust bad debt'
), monthly AS (
    SELECT SUBSTR(CAST(invoice_date AS TEXT), 1, 7) || '-01' AS month_start,
           SUM(quantity * price) AS sales_gbp,
           COUNT(DISTINCT invoice) AS orders
    FROM numbered
    WHERE invoice_date < '2010-12-01' OR invoice_date >= '2010-12-10'
       OR copy_number % 2 = 0
    GROUP BY SUBSTR(CAST(invoice_date AS TEXT), 1, 7)
)
SELECT month_start, ROUND(sales_gbp, 4) AS sales_gbp, orders,
       ROUND(1.0 * sales_gbp / orders, 2) AS average_order_gbp,
       CASE WHEN month_start = '2011-12-01' THEN 'Partial' ELSE 'Full' END AS coverage
FROM monthly
ORDER BY month_start;
