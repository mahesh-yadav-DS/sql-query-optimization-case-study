-- slow_query.sql
-- Original report query, before optimization.
-- Goal: total completed order value per customer, for customers who
-- signed up in the last 12 months, in the "Premium" tier.

-- PROBLEM 1: wrapping order_date in YEAR()/MONTH() functions makes the
-- filter non-SARGable — SQL Server can't use idx_orders_customer_date
-- efficiently because it has to evaluate the function on every row first.

-- PROBLEM 2: SELECT * pulls every column, including the wide, unused
-- `notes` column, which bloats the result set for no reason.

-- PROBLEM 3: a correlated subquery recalculates order totals per customer
-- row-by-row instead of doing it once via a join + aggregation.

SELECT *,
    (
        SELECT SUM(o2.order_amount)
        FROM orders o2
        WHERE o2.customer_id = c.customer_id
        AND o2.order_status = 'Completed'
    ) AS total_order_value
FROM customers c
WHERE c.customer_tier = 'Premium'
AND YEAR(c.signup_date) = YEAR(GETDATE())
   OR (YEAR(c.signup_date) = YEAR(GETDATE()) - 1 AND MONTH(c.signup_date) >= MONTH(GETDATE()))
ORDER BY total_order_value DESC;
