-- Business question: How many transaction lines lack a customer ID?
-- Result: 243,007 lines, or about 22.77% of all transaction lines.

SELECT COUNT(*) AS lines_missing_customer_id
FROM retail_transactions
WHERE customer_id IS NULL;

-- What percentage of transaction Lines have no customer ID?

SELECT
    COUNT(*) AS total_lines,
    COUNT(customer_id) AS lines_with_customer_id,
    COUNT(*) - COUNT(customer_id) AS lines_missing_customer_id,
    ROUND(
        100.0 * (COUNT(*) - COUNT(customer_id)) / COUNT(*),
        2
    ) AS percent_missing_customer_id
FROM retail_transactions;

-- How many cancellation Lines have no customer ID?

SELECT COUNT(*) AS cancellation_lines_missing_customer_id
FROM retail_transactions
WHERE invoice LIKE 'C%'
  AND customer_id IS NULL;

-- Compare missing customer-ID rates for cancellation and non-cancellation lines.
SELECT
    CASE
        WHEN invoice LIKE 'C%' THEN 'cancellation'
        ELSE 'non_cancellation'
    END AS transaction_type,
    COUNT(*) AS total_lines,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS lines_missing_customer_id,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE customer_id is NULL) / COUNT(*),
        2
    )   AS percent_missing_customer_id
FROM retail_transactions
GROUP BY
    CASE
        WHEN invoice LIKE 'C%' THEN 'cancellation'
        ELSE 'non_cancellation'
    END
ORDER BY transaction_type;

-- Which countries contain the most non-cancellation lines with missing customer IDs?

SELECT
    country,
    COUNT(*) AS lines_missing_customer_id
FROM retail_transactions
WHERE invoice NOT LIKE 'C%'
    AND customer_id IS NULL
GROUP BY country
ORDER BY lines_missing_customer_id DESC
LIMIT 10;

-- Compare missing customer-ID rates across countries.
-- Only include countries with at least 100 non-cancellation lines.

SELECT
    country,
    COUNT(*) AS total_non_cancellation_lines,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS lines_missing_customer_id,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE customer_id IS NULL) / COUNT(*),
        2
    ) AS percent_missing_customer_id
FROM retail_transactions
WHERE invoice NOT LIKE 'C%'
GROUP BY country
HAVING COUNT(*) >= 100
ORDER BY percent_missing_customer_id DESC;

-- Investigate cancellation references with zero or positive quantities.
SELECT invoice, description, quantity
FROM retail_transactions
WHERE invoice LIKE 'C%'
  AND quantity >= 0;

-- Inspect the observed exception and calculate its signed line amount.
SELECT
    invoice,
    stock_code,
    description,
    quantity,
    price,
    quantity * price AS line_amount,
    customer_id,
    invoice_date
FROM retail_transactions
WHERE invoice = 'C496350';

-- Check for missing invoice references.
SELECT COUNT(*) AS lines_missing_invoices
FROM retail_transactions
WHERE invoice IS NULL;

-- Inspect all bad-debt adjustments, including positive amounts.
SELECT
    invoice,
    description,
    quantity,
    price,
    quantity * price AS line_amount
FROM retail_transactions
WHERE description = 'Adjust bad debt';

-- Count bad-debt adjustment lines and calculate their net amount.
SELECT
    COUNT(*) AS adjustment_lines,
    SUM(quantity * price) AS net_bad_debt_adjustment
FROM retail_transactions
WHERE description = 'Adjust bad debt';

-- Inspect all transaction lines for one invoice.
SELECT *
FROM retail_transactions
WHERE invoice = '489434'
ORDER BY stock_code;

-- Find sets of transaction lines with identical values in all eight columns.
SELECT
    invoice, stock_code, description, quantity,
    invoice_date, price, customer_id, country,
    COUNT(*) AS occurrences
FROM retail_transactions
GROUP BY
    invoice, stock_code, description, quantity,
    invoice_date, price, customer_id, country
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 5;

-- Inspect the invoice with the most repeated line in our sample.
SELECT stock_code, description, quantity, price
FROM retail_transactions
WHERE invoice = '555524'
ORDER BY stock_code;

-- Estimate how many rows would be left over if each exact match counted once.
WITH exact_match_groups AS (
    SELECT COUNT(*) AS occurrences
    FROM retail_transactions
    GROUP BY
        invoice, stock_code, description, quantity,
        invoice_date, price, customer_id, country
    HAVING COUNT(*) > 1
)
SELECT SUM(occurrences - 1) AS extra_rows
FROM exact_match_groups;