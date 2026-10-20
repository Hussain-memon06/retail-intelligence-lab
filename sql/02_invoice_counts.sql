SELECT COUNT(*) AS transaction_lines
FROM retail_transactions;

SELECT COUNT(DISTINCT invoice) AS invoice_references
FROM retail_transactions;

SELECT COUNT(*) AS cancellation_lines
FROM retail_transactions
WHERE invoice LIKE 'C%';

SELECT COUNT(DISTINCT invoice) AS cancellation_invoice_references
FROM retail_transactions
WHERE invoice LIKE 'C%';