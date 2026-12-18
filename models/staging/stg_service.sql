select
    upper(trim(service_code)) as service_code,
    trim(service_name) as service_name,
    upper(trim(service_family)) as service_family
from {{ ref('seed_service') }}
