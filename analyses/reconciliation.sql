-- Reconciliação entre o detalhe (fct_work_order) e o agregado (fct_daily_operational_kpis).
with detail_totals as (
    select
        count(*) as detail_orders,
        sum(completed_on_time) as detail_on_time,
        sum(repeated_30d) as detail_repeated,
        sum(warranty_30d) as detail_warranty
    from {{ ref('fct_work_order') }}
),
agg_totals as (
    select
        sum(completed_orders) as agg_orders,
        sum(on_time_orders) as agg_on_time,
        sum(repeated_orders_30d) as agg_repeated,
        sum(warranty_orders_30d) as agg_warranty
    from {{ ref('fct_daily_operational_kpis') }}
)
select
    d.detail_orders,
    a.agg_orders,
    (d.detail_orders - a.agg_orders) as orders_diff,
    (d.detail_on_time - a.agg_on_time) as on_time_diff,
    (d.detail_repeated - a.agg_repeated) as repeated_diff,
    (d.detail_warranty - a.agg_warranty) as warranty_diff
from detail_totals d
cross join agg_totals a
