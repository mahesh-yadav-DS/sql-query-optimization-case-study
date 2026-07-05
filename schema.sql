-- schema.sql
-- Synthetic schema mirroring a typical operational reporting setup.
-- Run this first to create and populate the tables used in this case study.

CREATE TABLE customers (
    customer_id     INT PRIMARY KEY,
    customer_name   VARCHAR(100),
    region          VARCHAR(50),
    signup_date     DATE,
    customer_tier   VARCHAR(20)
);

CREATE TABLE orders (
    order_id        INT PRIMARY KEY,
    customer_id     INT FOREIGN KEY REFERENCES customers(customer_id),
    order_date      DATETIME,
    order_status    VARCHAR(20),
    order_amount    DECIMAL(10,2),
    product_category VARCHAR(50),
    notes           VARCHAR(500)      -- wide text column, rarely needed in reports
);

-- Only an index on customer_id + order_date exists initially,
-- which is realistic: most tables get indexed for their most obvious
-- access pattern, not necessarily the one a later report ends up needing.
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);

-- Populate with synthetic data (500k orders, 50k customers)
-- In practice: generated via a simple loop / script, omitted here for brevity.
-- See generate_synthetic_data.sql for the generation logic.
