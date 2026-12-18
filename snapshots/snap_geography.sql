{% snapshot snap_geography %}
{{
    config(
      target_schema='SNAPSHOTS',
      unique_key='geography_code',
      strategy='check',
      check_cols=['geography_name', 'area_code', 'area_name', 'state_code']
    )
}}
select * from {{ ref('stg_geography') }}
{% endsnapshot %}
