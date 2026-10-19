CREATE TABLE retail_transactions (
    invoice TEXT,
    stock_code TEXT,
    description TEXT,
    quantity INTEGER,
    invoice_date TIMESTAMP,
    price NUMERIC(12,4),
    customer_id INTEGER,
    country TEXT
);
