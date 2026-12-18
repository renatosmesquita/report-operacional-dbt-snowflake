{{ config(materialized='table') }}
with grouped as (
    select
        event_date as date_day,
        geography_code,
        service_code,
        count(*) as completed_orders,
        sum(scheduled_flag) as scheduled_orders,
        sum(completed_on_time) as on_time_orders,
        sum(repeated_30d) as repeated_orders_30d,
        sum(warranty_30d) as warranty_orders_30d
    from {{ ref('fct_work_order') }}
    group by 1, 2, 3
)
select
    date_day,
    geography_code,
    service_code,
    completed_orders,
    scheduled_orders,
    on_time_orders,
    repeated_orders_30d,
    warranty_orders_30d,
    on_time_orders / nullif(completed_orders, 0)::float as on_time_rate,
    repeated_orders_30d / nullif(completed_orders, 0)::float as repeat_rate_30d,
    warranty_orders_30d / nullif(completed_orders, 0)::float as warranty_rate_30d,
    current_timestamp() as dbt_loaded_at
from grouped
