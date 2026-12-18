with assignments as (
    select visitor_id, variant, device, cast(assigned_on as date) as assigned_on
    from {{ ref('assignments') }}
),
orders as (
    select visitor_id, order_id, cast(order_on as date) as order_on, amount_usd
    from {{ ref('orders') }}
)
select
    a.visitor_id,
    a.variant,
    a.device,
    a.assigned_on,
    case when count(o.order_id) > 0 then 1 else 0 end as converted,
    coalesce(sum(o.amount_usd), 0) as revenue_usd
from assignments a
left join orders o
    on a.visitor_id = o.visitor_id
    and o.order_on >= a.assigned_on
    and o.order_on < {{ dbt.dateadd('day', 7, 'a.assigned_on') }}
group by a.visitor_id, a.variant, a.device, a.assigned_on
