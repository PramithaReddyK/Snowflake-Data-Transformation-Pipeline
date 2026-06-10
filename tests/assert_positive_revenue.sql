-- Fails if any order in the mart has zero or negative gross revenue.
-- This blocks bad price/quantity data from reaching Power BI reports.
select
    order_id,
    gross_revenue
from {{ ref('fct_orders') }}
where gross_revenue <= 0
