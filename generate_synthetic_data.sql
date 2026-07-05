-- generate_synthetic_data.sql
-- Populates the schema with synthetic data for testing.
-- Adjust @customer_count and @order_count as needed for your own test runs.

DECLARE @customer_count INT = 50000;
DECLARE @order_count INT = 500000;
DECLARE @i INT = 1;

-- Populate customers
WHILE @i <= @customer_count
BEGIN
    INSERT INTO customers (customer_id, customer_name, region, signup_date, customer_tier)
    VALUES (
        @i,
        CONCAT('Customer_', @i),
        CASE (@i % 5)
            WHEN 0 THEN 'North'
            WHEN 1 THEN 'South'
            WHEN 2 THEN 'East'
            WHEN 3 THEN 'West'
            ELSE 'Central'
        END,
        DATEADD(DAY, -(@i % 1500), GETDATE()),
        CASE (@i % 3)
            WHEN 0 THEN 'Standard'
            WHEN 1 THEN 'Premium'
            ELSE 'Enterprise'
        END
    );
    SET @i += 1;
END;

-- Populate orders
SET @i = 1;
WHILE @i <= @order_count
BEGIN
    INSERT INTO orders (order_id, customer_id, order_date, order_status, order_amount, product_category, notes)
    VALUES (
        @i,
        ((@i % 50000) + 1),
        DATEADD(DAY, -(@i % 730), GETDATE()),
        CASE (@i % 4)
            WHEN 0 THEN 'Completed'
            WHEN 1 THEN 'Pending'
            WHEN 2 THEN 'Cancelled'
            ELSE 'Completed'
        END,
        CAST((RAND(CHECKSUM(NEWID())) * 500) AS DECIMAL(10,2)),
        CASE (@i % 6)
            WHEN 0 THEN 'Electronics'
            WHEN 1 THEN 'Apparel'
            WHEN 2 THEN 'Home'
            WHEN 3 THEN 'Books'
            WHEN 4 THEN 'Toys'
            ELSE 'Other'
        END,
        REPLICATE('x', 200)  -- simulate a wide unused text column
    );
    SET @i += 1;
END;
