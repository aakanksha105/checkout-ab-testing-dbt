with reconstructed as (
    select f.visitor_id, d.device_name, v.variant_name, t.date_key, f.converted, f.revenue_usd
    from {{ ref('fact_checkout') }} f
    join {{ ref('dim_device') }} d on d.device_key=f.device_key
    join {{ ref('dim_variant') }} v on v.variant_key=f.variant_key
    join {{ ref('dim_date') }} t on t.date_key=f.date_key
)
select visitor_id, device, variant, assigned_on, converted, revenue_usd
from {{ ref('experiment_visitors') }}
except
select * from reconstructed
