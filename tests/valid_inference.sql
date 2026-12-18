select 'invalid inference' as issue
from {{ ref('experiment_inference') }}
having count(*) <> 1
union all
select 'insufficient observations' as issue
from {{ ref('experiment_inference') }}
where least(control_conversions, treatment_conversions,
    n_control - control_conversions, n_treatment - treatment_conversions) < 10
