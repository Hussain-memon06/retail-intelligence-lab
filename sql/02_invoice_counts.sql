SELECT COUNT(*) AS transaction_lines
FROM retail_transactions;

SELECT COUNT(DISTINCT invoice) AS invoice_references
FROM retail_transactions;
