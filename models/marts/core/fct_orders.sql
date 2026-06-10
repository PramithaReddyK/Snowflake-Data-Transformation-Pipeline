{{
    config(
        materialized='incremental',
        unique_key='order_id',
        on_schema_change='sync_all_columns',
        cluster_by=['order_date']
    )
}}

with orders as (
    select * from {{ ref('int_orders_enriched') }}

    {% if is_incremental() %}
        where updated_at > (select max(updated_at) from {{ this }})
    {% endif %}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['order_id']) }} as order_sk,
        order_id,
        customer_id,
        product_id,
        sku,
        product_name,
        category,
        quantity,
        unit_price,
        gross_revenue,
        total_cost,
        gross_profit,
        round(
            case
                when gross_revenue = 0 then 0
                else gross_profit / gross_revenue * 100
            end, 2
        )                                       as gross_margin_pct,
        status,
        order_date,
        order_month,
        order_year,
        updated_at,
        current_timestamp()                     as dbt_updated_at
    from orders
)

select * from final
