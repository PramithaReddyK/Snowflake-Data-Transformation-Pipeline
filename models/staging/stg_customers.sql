with source as (
    select * from {{ source('raw', 'raw_customers') }}
),

renamed as (
    select
        customer_id::integer          as customer_id,
        trim(first_name)              as first_name,
        trim(last_name)               as last_name,
        lower(trim(email))            as email,
        initcap(trim(country))        as country,
        signup_date::date             as signup_date,
        updated_at::timestamp_ntz     as updated_at
    from source
    where email is not null
      and customer_id is not null
)

select * from renamed
