{{ config(materialized='table') }}
with dates as (
    select distinct event_date as date_day
    from {{ ref('int_work_order_metrics') }}
)
select
    date_day,
    year(date_day) as year_number,
    month(date_day) as month_number,
    day(date_day) as day_number,
    dayofweekiso(date_day) as iso_day_of_week,
    to_char(date_day, 'YYYY-MM') as year_month
from dates
