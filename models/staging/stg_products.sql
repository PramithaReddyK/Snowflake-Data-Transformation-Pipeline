with source as (
    select * from {{ ref('raw_products') }}
),

renamed as (
    select
        product_id::integer           as product_id,
        trim(product_name)            as product_name,
        initcap(trim(category))       as category,
        unit_price::float             as unit_price,
        cost_price::float             as cost_price,
        (unit_price::float
            - cost_price::float)      as gross_margin,
        upper(trim(sku))              as sku,
        is_active::boolean            as is_active,
        created_at::date              as created_at,
        updated_at::date              as updated_at
    from source
)

select * from renamed
