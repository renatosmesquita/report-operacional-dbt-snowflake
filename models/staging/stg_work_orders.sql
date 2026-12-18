with source_data as (
    select * from {{ source('raw', 'raw_work_orders') }}
),
deduplicated as (
    select
        work_order_id,
        try_to_date(event_date) as event_date,
        upper(trim(geography_code)) as geography_code,
        upper(trim(service_code)) as service_code,
        upper(trim(technician_id)) as technician_id,
        upper(trim(status)) as status,
        try_to_number(scheduled_flag) as scheduled_flag,
        try_to_number(completed_on_time) as completed_on_time,
        try_to_number(repeated_30d) as repeated_30d,
        try_to_number(warranty_30d) as warranty_30d,
        try_to_timestamp_ntz(source_updated_at) as source_updated_at
    from source_data
    qualify row_number() over (
        partition by work_order_id
        order by try_to_timestamp_ntz(source_updated_at) desc
    ) = 1
)
select * from deduplicated
where work_order_id is not null
