{{
    config(
        materialized='incremental',
        unique_key='customer_id',
        on_schema_change='sync_all_columns'
    )
}}

with customer_orders as (
    select * from {{ ref('int_customer_orders') }}

    {% if is_incremental() %}
        -- Re-process customers whose order activity changed since last run
        where customer_id in (
            select distinct customer_id
            from {{ ref('stg_orders') }}
            where updated_at > (select max(dbt_updated_at) from {{ this }})
        )
    {% endif %}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['customer_id']) }} as customer_sk,
        customer_id,
        first_name,
        last_name,
        first_name || ' ' || last_name                as full_name,
        email,
        country,
        signup_date,
        total_orders,
        lifetime_revenue,
        lifetime_gross_profit,
        round(avg_order_value, 2)                      as avg_order_value,
        first_order_date,
        most_recent_order_date,
        customer_tenure_days,
        distinct_categories_purchased,
        customer_segment,
        current_timestamp()                            as dbt_updated_at
    from customer_orders
)

select * from final
