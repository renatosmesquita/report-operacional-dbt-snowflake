select *
from {{ ref('fct_daily_operational_kpis') }}
where on_time_rate < 0 or on_time_rate > 1
   or repeat_rate_30d < 0 or repeat_rate_30d > 1
   or warranty_rate_30d < 0 or warranty_rate_30d > 1
