{{ config(materialized='table') }}
select service_code, service_name, service_family
from {{ ref('stg_service') }}
