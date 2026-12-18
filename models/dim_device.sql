select distinct device as device_key, device as device_name from {{ ref('assignments') }}
