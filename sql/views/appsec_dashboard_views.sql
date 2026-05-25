-- Starter warehouse views for the AppSec executive dashboard.
-- Assumes two raw tables already exist:
--   raw_appsec_vulnerabilities
--   raw_appsec_date_dimension
-- Adjust boolean/date casting to match your warehouse dialect if needed.

create or replace view vw_appsec_vulnerability_fact as
select
    finding_id,
    snapshot_month,
    snapshot_month_start,
    source_tool,
    source_category,
    severity,
    status,
    opened_date,
    closed_date,
    is_overdue,
    sla_breached,
    age_days,
    time_to_resolve_days,
    requires_decision,
    asset_group,
    case when status = 'Open' then 1 else 0 end as is_active,
    case when status = 'Closed' then 1 else 0 end as is_fixed,
    case when severity = 'Critical' and status = 'Open' then 1 else 0 end as is_critical_open
from raw_appsec_vulnerabilities;

create or replace view vw_appsec_dashboard_kpis as
with latest_month as (
    select max(snapshot_month_start) as snapshot_month_start
    from vw_appsec_vulnerability_fact
),
latest_fact as (
    select f.*
    from vw_appsec_vulnerability_fact f
    join latest_month lm
      on f.snapshot_month_start = lm.snapshot_month_start
)
select
    max(snapshot_month_start) as snapshot_month_start,
    count(*) as total_vulnerabilities,
    sum(case when severity = 'Critical' and status = 'Open' then 1 else 0 end) as critical_open,
    sum(case when status = 'Open' and is_overdue then 1 else 0 end) as overdue,
    round(
        100.0 * sum(case when not sla_breached then 1 else 0 end) / nullif(count(*), 0),
        1
    ) as sla_compliance_pct,
    round(
        avg(case when status = 'Closed' then time_to_resolve_days end),
        1
    ) as mttr_days,
    least(
        100,
        round(
            (
                (
                    sum(case when status = 'Open' and severity = 'Critical' then 100 else 0 end) +
                    sum(case when status = 'Open' and severity = 'High' then 70 else 0 end) +
                    sum(case when status = 'Open' and severity = 'Medium' then 40 else 0 end) +
                    sum(case when status = 'Open' and severity = 'Low' then 15 else 0 end)
                ) / nullif(sum(case when status = 'Open' then 1 else 0 end), 0)
            ) +
            (
                15.0 * sum(case when status = 'Open' and is_overdue then 1 else 0 end) /
                nullif(sum(case when status = 'Open' then 1 else 0 end), 0)
            ),
            0
        )
    ) as risk_score,
    sum(case when requires_decision then 1 else 0 end) as requires_decision_count
from latest_fact;

create or replace view vw_appsec_monthly_trend as
select
    snapshot_month_start,
    snapshot_month,
    sum(case when status = 'Open' then 1 else 0 end) as active_count,
    sum(case when status = 'Open' and is_overdue then 1 else 0 end) as overdue_count,
    sum(case when status = 'Closed' then 1 else 0 end) as fixed_count
from vw_appsec_vulnerability_fact
group by
    snapshot_month_start,
    snapshot_month
order by snapshot_month_start;

create or replace view vw_appsec_source_coverage as
with monthly_source as (
    select
        snapshot_month_start,
        source_tool,
        count(*) as total_findings,
        sum(case when severity = 'Critical' and status = 'Open' then 1 else 0 end) as critical_count,
        round(
            100.0 * sum(case when not sla_breached then 1 else 0 end) / nullif(count(*), 0),
            1
        ) as sla_compliance_pct
    from vw_appsec_vulnerability_fact
    group by
        snapshot_month_start,
        source_tool
),
ranked as (
    select
        snapshot_month_start,
        source_tool,
        total_findings,
        critical_count,
        sla_compliance_pct,
        lag(total_findings) over (
            partition by source_tool
            order by snapshot_month_start
        ) as previous_total_findings,
        lag(sla_compliance_pct) over (
            partition by source_tool
            order by snapshot_month_start
        ) as previous_sla_compliance_pct,
        row_number() over (
            partition by source_tool
            order by snapshot_month_start desc
        ) as month_rank
    from monthly_source
)
select
    snapshot_month_start,
    source_tool,
    total_findings,
    critical_count,
    sla_compliance_pct,
    total_findings - coalesce(previous_total_findings, 0) as mom_total_delta,
    round(
        sla_compliance_pct - coalesce(previous_sla_compliance_pct, 0),
        1
    ) as mom_sla_delta_pct_points
from ranked
where month_rank = 1
order by source_tool;

create or replace view vw_appsec_date_dimension as
select
    date,
    month_label,
    month_sort_key,
    quarter_label
from raw_appsec_date_dimension
order by month_sort_key;
