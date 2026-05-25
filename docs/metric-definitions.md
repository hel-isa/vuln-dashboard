# Metric definitions

## KPI definitions

| KPI | Definition | Power BI measure | Notes |
| --- | --- | --- | --- |
| Risk Score | Normalized 0-100 score based on open-finding severity mix plus an overdue boost | `Risk Score` | Weighted average of open Critical/High/Medium/Low findings with an overdue premium, capped at 100 |
| Critical Open | Open findings with severity `Critical` | `Critical Open` | Use as a headline risk pressure indicator |
| SLA Compliance % | Share of findings not in breach of SLA | `SLA Compliance %` | Includes both open and closed findings in the current filter context |
| MTTR (Days) | Average resolution time for closed findings | `MTTR Days` | Uses `time_to_resolve_days` for records with `status = Closed` |
| Overdue | Open findings flagged as overdue | `Overdue` | Matches operational SLA breach narrative |
| Total Vulnerabilities | Count of fact rows in the current filter context | `Total Vulnerabilities` | Useful for totals, trend series, and source blocks |

## Month-over-month (MoM) delta measures

Each KPI has a companion **PM** (previous month) measure and a **Δ** (delta) measure.
Use the Δ measures as the second value on KPI cards to show the badge from the mockup (e.g. `↑ 5pts vs last month`).

| Measure | What it calculates | Format |
| --- | --- | --- |
| `Risk Score PM` | Risk Score for the previous calendar month | `0` |
| `Risk Score MoM Δ` | `Risk Score` − `Risk Score PM` | `+0;-0;0` |
| `Critical Open PM` | Critical Open for the previous month | `0` |
| `Critical Open MoM Δ` | `Critical Open` − `Critical Open PM` | `+0;-0;0` |
| `SLA Compliance % PM` | SLA Compliance % for the previous month | `0.0%` |
| `SLA Compliance MoM Δ` | `SLA Compliance %` − `SLA Compliance % PM` | `+0.0%;-0.0%;0.0%` |
| `MTTR Days PM` | MTTR Days for the previous month | `0.0` |
| `MTTR Days MoM Δ` | `MTTR Days` − `MTTR Days PM` | `+0.0;-0.0;0.0` |
| `Overdue PM` | Overdue count for the previous month | `0` |
| `Overdue MoM Δ` | `Overdue` − `Overdue PM` | `+0;-0;0` |

> **Sign convention:** for Risk Score, Critical Open, and Overdue a positive delta is bad (rising risk). For SLA Compliance a positive delta is good (improving). For MTTR a negative delta is good (faster resolution). Apply conditional formatting in the card visual accordingly.

## Narrative headline measure

| Measure | Output example |
| --- | --- |
| `Narrative Headline` | `Risk is Moderate — overdue vulns rising, MTTR improving.` |

Logic: derives the risk label from `Risk Score` (Low / Moderate / High), overdue trend from `Overdue MoM Δ`, and MTTR trend from `MTTR Days MoM Δ`. Drop onto a **Card** visual in the executive banner row.

## Field glossary

| Field | Type | Description |
| --- | --- | --- |
| `finding_id` | Text | Stable identifier for a finding snapshot row |
| `snapshot_month` | Text | Executive-facing month label, sorted by `snapshot_month_start` |
| `snapshot_month_start` | Date | Month start used for relationships and trend ordering |
| `source_tool` | Text | Source block label such as `Container·Prisma` |
| `source_category` | Text | Higher-level source family (`Container`, `SCA`, `SAST`, `Pen Test`, `Secrets`) |
| `severity` | Text | Critical, High, Medium, or Low |
| `status` | Text | `Open` or `Closed` |
| `opened_date` | Date | Date the finding entered the tracked backlog |
| `closed_date` | Date | Date the finding was remediated; blank for open findings |
| `is_overdue` | Boolean | Indicates an open finding is past the SLA target |
| `sla_breached` | Boolean | Indicates the finding missed SLA |
| `age_days` | Whole number | Age of the finding in days at the snapshot point |
| `time_to_resolve_days` | Whole number | Elapsed days to closure for fixed findings |
| `requires_decision` | Boolean | Flags issues that should surface in the executive narrative |
| `asset_group` | Text | Application or platform grouping for drill-in and narrative context |
