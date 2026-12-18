{{ config(materialized='table') }}
select
    geography_code,
    geography_name,
    area_code,
    area_name,
    state_code
from {{ ref('stg_geography') }}
