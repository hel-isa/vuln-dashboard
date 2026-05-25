# Report layout

## Page 1: CISO View

| Zone | Visual | Binding / intent |
| --- | --- | --- |
| Header | Text box title: `AppSec Dashboard` | Fixed report title |
| Header | Button tabs: `CISO View` and `VP Executive Brief` | Page navigation between the two executive pages |
| Header | Text box for current date | Use `TODAY()` or a report-level date card aligned right |
| Header | Text box confidentiality label | Example: `Confidential - Internal Use Only` |
| Headline banner | Card bound to `Narrative Headline` measure | Renders live sentence: "Risk is Moderate — overdue vulns rising, MTTR improving." |
| Row 1 | Gauge for `Risk Score` + Card for `Risk Score MoM Δ` | Show 0-100 scale; delta badge below |
| Row 1 | Card for `Critical Open` + `Critical Open MoM Δ` | Positive delta = bad; red conditional format |
| Row 1 | Card for `SLA Compliance %` + `SLA Compliance MoM Δ` | Add reference line at 80%; positive delta = good |
| Row 1 | Card for `MTTR Days` + `MTTR Days MoM Δ` | Negative delta = good (faster resolution) |
| Row 1 | Card for `Overdue` + `Overdue MoM Δ` | Positive delta = bad; red conditional format |
| Row 2 | Line chart | Axis: `Date[month_label]`; values: Active, Overdue, Fixed |
| Row 2 | Donut chart | Legend: `severity`; values: `Total Vulnerabilities` |
| Row 2 | Narrative callout cards | Filter `requires_decision = TRUE()` and summarize top decision items |
| Row 3 | Source coverage blocks | One block each for Container·Prisma, SCA·Lifecycle, SAST·Coverity, Pen Test, Secrets·Coverity |

## Page 2: VP Executive Brief

| Zone | Visual | Binding / intent |
| --- | --- | --- |
| Header | Same header treatment as page 1 | Preserve executive consistency |
| Summary band | Three concise KPI cards | Prioritize `Risk Score`, `Critical Open`, `SLA Compliance %` |
| Trend section | 6-month trend line | Same trend logic, simplified annotations |
| Portfolio section | Source coverage summary | Reuse source blocks or a matrix-like card layout |
| Commentary section | Narrative callout | Frame business decisions, owners, and remediation asks |

## Visual implementation notes

- Use the custom theme in `powerbi/themes/appsec-theme.json` before final visual formatting.
- Keep month ordering tied to the sort columns defined in TMDL; do not re-create textual month sorting in visuals.
- For KPI deltas, create period-over-period measures in Desktop once the baseline PBIR files are generated.
