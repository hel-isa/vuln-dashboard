# Power BI build guide

1. Open Power BI Desktop and enable these preview features:
   - **Power BI Project (.pbip) save option**
   - **Store semantic model using TMDL format**
   - **Store reports using enhanced metadata format (PBIR)**
2. Open the repository root and launch `appsec-dashboard.pbip`.
3. Confirm the semantic model loads from the starter CSV files under `data/sample/`.
4. Import the custom theme from `powerbi/themes/appsec-theme.json`.
5. In Model view, verify:
   - `Vulnerabilities[snapshot_month_start]` relates to `Date[date]`
   - `Vulnerabilities[snapshot_month]` is sorted by `snapshot_month_start`
   - `Date[month_label]` is sorted by `month_sort_key`
6. Build the report pages following `docs/report-layout.md`.
7. Add the header elements:
   - `AppSec Dashboard`
   - `CISO View`
   - `VP Executive Brief`
   - live date
   - confidentiality label
8. Add the KPI row using the six starter measures. The MoM delta measures (`Risk Score MoM Δ`, `Critical Open MoM Δ`, etc.) and the `Narrative Headline` measure are already defined in the semantic model — drop them directly onto cards without creating anything new in Desktop.
9. Add the 6-month trend line, severity donut, narrative callouts, and source coverage blocks.
10. Save the report in Desktop to generate PBIR files under `AppSec.Report/definition/`.
11. Review the generated JSON, remove any accidental local-only artifacts, and commit the resulting text files.
12. When moving to production data, update the M partitions or swap the semantic model to warehouse tables and keep the relative-path sample version on a starter branch for onboarding.

## Recommended build sequence

1. Keep the starter CSV-backed semantic model working first.
2. Build page layout and theme formatting.
3. Add period-over-period and narrative helper measures.
4. Replace sample data with governed warehouse views from `sql/views/appsec_dashboard_views.sql`.

## Publish notes

- Desktop publish is fine for early iteration.
- For managed promotion, favor Fabric Git Integration or deployment APIs.
- If the report should point at a deployed semantic model instead of the local folder, replace the `byPath` dataset reference in `AppSec.Report/definition.pbir` with a `byConnection` reference in the release workflow.
