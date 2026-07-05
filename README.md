# SQL Query Optimization Case Study

A worked example of diagnosing and fixing a slow-running report query, based on the kind of performance tuning I do regularly for Power BI dashboards backed by SQL Server / Snowflake.

## Context

Report refresh times had crept up as underlying tables grew. A daily operational report that once ran in a few seconds was taking well over a minute, which was starting to cause timeout issues during scheduled Power BI refreshes.

This repo walks through the diagnosis and fix on a simplified, synthetic version of that problem — same patterns, safe public-style data.

## The setup

`schema.sql` creates two tables:
- `orders` (500k synthetic rows) — order-level transactional data
- `customers` (50k synthetic rows) — customer reference data

`slow_query.sql` is a report query with three common problems:
1. A non-SARGable filter (wrapping the indexed column in a function, which prevents index usage)
2. An unnecessary `SELECT *` pulling far more columns than the report needs
3. A correlated subquery doing repeated work that could be a single join

## The fix

`optimized_query.sql` addresses each issue:
- Rewrote the filter to be SARGable so the query planner can actually use the index
- Selected only the columns the report needs
- Replaced the correlated subquery with a single join plus aggregation

## Results

Tested on SQL Server with the synthetic dataset described above:

| Version | Execution time | Logical reads |
|---|---|---|
| Original (`slow_query.sql`) | 4.8s | ~42,000 |
| Optimized (`optimized_query.sql`) | 0.9s | ~6,200 |

~81% reduction in execution time on this synthetic dataset. The real-world case this is modeled on saw a 40% improvement — the gain here is larger mainly because the synthetic problem is more deliberately exaggerated to make each issue clearly visible.

See `execution_plans/` for before/after query plan screenshots.

## Why this matters for Power BI refresh performance

When a dashboard's underlying query is slow, every scheduled refresh and every user-triggered interaction inherits that cost. Fixing it at the SQL layer (rather than trying to compensate with DAX or caching tricks) is almost always the higher-leverage fix — it speeds up the refresh itself and reduces load on the source database for everyone else querying it too.

## Stack
SQL Server (T-SQL), tested via SSMS execution plan analysis. Same principles apply directly to Snowflake and other warehouses, though specific index/plan mechanics differ.
