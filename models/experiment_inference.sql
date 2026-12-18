with arms as (
    select
        c.visitors as n_control, t.visitors as n_treatment,
        c.conversions as control_conversions, t.conversions as treatment_conversions,
        c.conversion_rate as control_rate, t.conversion_rate as treatment_rate,
        c.revenue_per_visitor as control_rpv, t.revenue_per_visitor as treatment_rpv
    from {{ ref('experiment_summary') }} c
    cross join {{ ref('experiment_summary') }} t
    where c.variant = 'control' and t.variant = 'treatment'
),
rates as (
    select *,
        treatment_rate - control_rate as lift,
        1.0 * (control_conversions + treatment_conversions) /
            nullif(n_control + n_treatment, 0) as pooled_rate,
        1.0 / n_control + 1.0 / n_treatment as inverse_n
    from arms
),
errors as (
    select *,
        sqrt(pooled_rate * (1 - pooled_rate) * inverse_n) as pooled_se,
        sqrt(control_rate * (1 - control_rate) / n_control
            + treatment_rate * (1 - treatment_rate) / n_treatment) as unpooled_se
    from rates
)
select
    n_control, n_treatment, control_conversions, treatment_conversions,
    control_rate, treatment_rate, lift,
    lift / nullif(control_rate, 0) as relative_lift,
    lift / nullif(pooled_se, 0) as conversion_z,
    lift - 1.959964 * unpooled_se as ci_low,
    lift + 1.959964 * unpooled_se as ci_high,
    power(n_control - n_treatment, 2) / (n_control + n_treatment) as srm_chi_square,
    control_rpv, treatment_rpv
from errors
