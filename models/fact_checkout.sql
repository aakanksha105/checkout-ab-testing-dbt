-- One row per randomized shopper, including visitors with no qualifying order.
{{ config(materialized='table') }}
select visitor_id, assigned_on as date_key, device as device_key,
       variant as variant_key, converted, revenue_usd
from {{ ref('experiment_visitors') }}
