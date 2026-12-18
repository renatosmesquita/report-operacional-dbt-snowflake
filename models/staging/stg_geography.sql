select
    upper(trim(geography_code)) as geography_code,
    trim(geography_name) as geography_name,
    upper(trim(area_code)) as area_code,
    trim(area_name) as area_name,
    upper(trim(state_code)) as state_code
from {{ ref('seed_geography') }}
