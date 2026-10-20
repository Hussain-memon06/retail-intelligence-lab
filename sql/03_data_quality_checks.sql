SELECT COUNT(*) AS lines_missing_customer_id
FROM retail_transactions
WHERE customer_id IS NULL;