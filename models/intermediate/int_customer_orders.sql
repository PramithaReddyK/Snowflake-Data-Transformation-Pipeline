with orders as (
    select * from {{ ref('int_orders_enriched') }}
),

customers as (
    select * from {{ ref('stg_customers') }}
),

order_aggregates as (
    select
        customer_id,
        count(distinct order_id)          as total_orders,
        sum(gross_revenue)                as lifetime_revenue,
        sum(gross_profit)                 as lifetime_gross_profit,
        avg(gross_revenue)                as avg_order_value,
        min(order_date)                   as first_order_date,
        max(order_date)                   as most_recent_order_date,
        datediff(
            'day',
            min(order_date),
            max(order_date)
        )                                 as customer_tenure_days,
        count(distinct category)          as distinct_categories_purchased
    from orders
    group by 1
),

final as (
    select
        c.customer_id,
        c.first_name,
        c.last_name,
        c.email,
        c.country,
        c.signup_date,
        coalesce(a.total_orders, 0)           as total_orders,
        coalesce(a.lifetime_revenue, 0)       as lifetime_revenue,
        coalesce(a.lifetime_gross_profit, 0)  as lifetime_gross_profit,
        coalesce(a.avg_order_value, 0)        as avg_order_value,
        a.first_order_date,
        a.most_recent_order_date,
        coalesce(a.customer_tenure_days, 0)   as customer_tenure_days,
        coalesce(a.distinct_categories_purchased, 0) as distinct_categories_purchased,
        case
            when a.total_orders is null         then 'no_orders'
            when a.lifetime_revenue >= 500      then 'high_value'
            when a.lifetime_revenue >= 200      then 'mid_value'
            else 'low_value'
        end                                   as customer_segment
    from customers c
    left join order_aggregates a
        on c.customer_id = a.customer_id
)

select * from final
