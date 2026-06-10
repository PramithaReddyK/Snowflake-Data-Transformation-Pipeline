with source as (
    select * from {{ source('raw', 'raw_orders') }}
),

renamed as (
    select
        order_id::integer                       as order_id,
        customer_id::integer                    as customer_id,
        product_id::integer                     as product_id,
        quantity::integer                       as quantity,
        unit_price::float                       as unit_price,
        (quantity::integer * unit_price::float) as gross_revenue,
        lower(trim(status))                     as status,
        order_date::date                        as order_date,
        updated_at::timestamp_ntz               as updated_at
    from source
)

select * from renamed
