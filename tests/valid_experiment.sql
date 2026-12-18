select visitor_id from {{ ref('assignments') }}
where variant not in ('control', 'treatment')
union all
select o.visitor_id from {{ ref('orders') }} o
left join {{ ref('assignments') }} a on o.visitor_id = a.visitor_id
where a.visitor_id is null or o.amount_usd is null or o.amount_usd <= 0
