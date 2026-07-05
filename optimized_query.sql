-- optimized_query.sql
-- Optimized version of slow_query.sql.
-- Same output, same business logic — rewritten to actually use the
-- existing index and avoid redundant work.

-- FIX 1: signup_date filter rewritten as a plain date-range comparison
-- (SARGable) instead of wrapping the column in YEAR()/MONTH().
-- This lets the query planner use an index on signup_date if one exists,
-- and avoids evaluating a function on every single row.

-- FIX 2: only select the columns the report actually needs.

-- FIX 3: correlated subquery replaced with a single join + GROUP BY,
-- so order totals are calculated once per customer via aggregation
-- rather than once per row via a repeated subquery scan.

SELECT
    c.customer_id,
    c.customer_name,
    c.region,
    c.customer_tier,
    SUM(o.order_amount) AS total_order_value
FROM customers c
INNER JOIN orders o
    ON o.customer_id = c.customer_id
    AND o.order_status = 'Completed'
WHERE c.customer_tier = 'Premium'
AND c.signup_date >= DATEADD(MONTH, -12, CAST(GETDATE() AS DATE))
GROUP BY c.customer_id, c.customer_name, c.region, c.customer_tier
ORDER BY total_order_value DESC;

-- Optional supporting index for this specific query pattern:
-- CREATE INDEX idx_customers_tier_signup ON customers(customer_tier, signup_date)
--     INCLUDE (customer_name, region);
