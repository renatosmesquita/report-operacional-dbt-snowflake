select *
from {{ ref('fct_daily_operational_kpis') }}
where on_time_orders > completed_orders
   or scheduled_orders > completed_orders
   or repeated_orders_30d > completed_orders
   or warranty_orders_30d > completed_orders
