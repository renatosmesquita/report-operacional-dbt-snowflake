select
    w.work_order_id,
    w.event_date,
    w.geography_code,
    w.service_code,
    w.technician_id,
    w.scheduled_flag,
    w.completed_on_time,
    w.repeated_30d,
    w.warranty_30d,
    g.state_code,
    g.area_code,
    s.service_family
from {{ ref('stg_work_orders') }} w
left join {{ ref('stg_geography') }} g using (geography_code)
left join {{ ref('stg_service') }} s using (service_code)
where w.status = 'COMPLETED'
