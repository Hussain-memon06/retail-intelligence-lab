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
