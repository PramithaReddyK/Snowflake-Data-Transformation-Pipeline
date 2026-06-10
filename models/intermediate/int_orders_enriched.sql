with orders as (
    select * from {{ ref('stg_orders') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

enriched as (
    select
        o.order_id,
        o.customer_id,
        o.product_id,
        p.product_name,
        p.category,
        p.sku,
        o.quantity,
        o.unit_price,
        o.gross_revenue,
        p.cost_price,
        (o.quantity * p.cost_price)                   as total_cost,
        (o.gross_revenue - (o.quantity * p.cost_price)) as gross_profit,
        o.status,
        o.order_date,
        date_trunc('month', o.order_date)             as order_month,
        date_trunc('year', o.order_date)              as order_year,
        o.updated_at
    from orders o
    inner join products p
        on o.product_id = p.product_id
    where o.status not in ('cancelled', 'returned')
)

select * from enriched
