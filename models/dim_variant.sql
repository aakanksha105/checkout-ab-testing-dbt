select distinct variant as variant_key, variant as variant_name from {{ ref('assignments') }}
