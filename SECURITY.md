# Security Policy

## Supported versions
This dashboard starter is maintained on the `main` branch. Security fixes go to `main`; older commits and forks are not supported.

## Reporting a vulnerability
Please **do not open a public issue** for a security problem.

Report it privately through GitHub's private vulnerability reporting: open the **Security** tab of this repository and choose **Report a vulnerability**. Only the maintainer can see the report until a fix is ready.

Please include:
- what is affected (file, component or workflow)
- steps to reproduce, or a proof of concept if it is safe to share
- the impact you expect
- a suggested fix, if you have one

## What is in scope
- The SQL view contract (`sql/views/`) and anything that could expose data beyond what the dashboard needs
- The semantic model and report definitions (`AppSec.SemanticModel/`, `AppSec.Report/`)
- Sample data: it must stay synthetic; report anything that looks like real hostnames, people or findings
- Secrets, connection strings or credentials committed to the repository

## Out of scope
- Findings in third-party services or dependencies with no practical impact on this repository
- Theoretical issues without a realistic exploit path
- Missing hardening that is already listed as a known limitation in the README

## What to expect
- Acknowledgement within 5 business days
- Triage and, if confirmed, a fix or mitigation on `main`
- Coordinated disclosure: details are published only after a fix is available
