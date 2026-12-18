select
    variant,
    count(*) as visitors,
    sum(converted) as conversions,
    avg(cast(converted as double)) as conversion_rate,
    avg(cast(revenue_usd as double)) as revenue_per_visitor
from {{ ref('experiment_visitors') }}
group by variant
