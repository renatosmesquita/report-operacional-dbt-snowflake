{{ config(materialized='incremental', unique_key='work_order_id', incremental_strategy='merge') }}
select
    work_order_id,
    event_date,
    geography_code,
    service_code,
    technician_id,
    state_code,
    area_code,
    service_family,
    scheduled_flag,
    completed_on_time,
    repeated_30d,
    warranty_30d
from {{ ref('int_work_order_metrics') }}
{% if is_incremental() %}
where event_date >= dateadd(day, -{{ var('operational_lookback_days') }}, (select coalesce(max(event_date), '1900-01-01') from {{ this }}))
{% endif %}
