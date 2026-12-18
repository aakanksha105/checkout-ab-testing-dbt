with dates as (
    select distinct cast(assigned_on as date) as date_key from {{ ref('assignments') }}
)
select date_key, extract(year from date_key) as calendar_year,
       extract(month from date_key) as calendar_month,
       extract(day from date_key) as day_of_month
from dates
