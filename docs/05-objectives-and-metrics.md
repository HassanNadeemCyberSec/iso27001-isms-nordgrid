# 5. Objectives and metrics

ISO/IEC 27001:2022 clauses 6.2 and 9.1

Each objective has a metric, a target, a source and an owner, so it can be measured the same way
every time. The identity metrics can be measured automatically from the Entra ID tenant.

## 5.1 Objectives for 2027

| # | Objective | Metric | Target | Source | Owner | Frequency |
|---|---|---|---|---|---|---|
| O1 | Every user signs in with MFA | Enabled users with at least one MFA method / all enabled users | 100% | Entra ID authentication methods | IAM team | Monthly |
| O2 | Admin access is minimal | Permanent Global Administrators (without break-glass) | 1 to 2 | Entra ID role assignments | CISO | Monthly |
| O3 | Leavers lose access at once | Leavers whose account is still enabled the day after their end date | 0 | HR file vs Entra ID (JML log) | IAM team | Each JML run |
| O4 | Access is reviewed on time | Access review items decided by the deadline | 100% | Access review evidence | CISO | Quarterly |
| O5 | No orphan accounts | Enabled accounts with no HR record (except service and break-glass) | 0 | HR file vs Entra ID | IAM team | Monthly |
| O6 | Application credentials are short-lived | App credentials valid longer than policy (secrets 6 months, certificates 12 months) | 0 | Non-human identity inventory | IAM team | Monthly |
| O7 | No expired credentials left behind | Expired app secrets or certificates still registered | 0 | Non-human identity inventory | IAM team | Monthly |
| O8 | Emergency access is ready | Break-glass accounts that exist, are excluded from Conditional Access and were tested in the last 6 months | 2 | Entra ID, test record | CISO | Half-yearly |
| O9 | Incidents are reported on time | Significant incidents reported to the BSI within 24 hours | 100% | Incident records | SOC | Per incident |
| O10 | Staff are trained | Staff who completed awareness training this year | 95% | Training system | CISO | Yearly |

## 5.2 First measurement (lab tenant, 3 December 2026)

| # | Result | Target met? | Comment |
|---|---|---|---|
| O1 | 5 enabled test users have no MFA method | No | Lab users never signed in; action T5 |
| O2 | 1 permanent Global Administrator (personal account removed in the access review) | Yes | |
| O3 | 0 | Yes | Leaver Lee Gu disabled by JML automation |
| O4 | 24 of 24 items decided | Yes | Campaign AR-2026-12-03 |
| O5 | 0 | Yes | |
| O6 | NordGrid-HR-Sync has a two-year secret | No | Deliberately flawed lab app (Project 4); action T6 |
| O7 | 0 expired; NordGrid-Legacy-Reporting secret expires on 13 December | Yes | Rotate or retire the app before it expires |
| O8 | 1 break-glass account | No | Action T2 |
| O9 | No incidents | n/a | |
| O10 | Not measured in the lab | n/a | |

## 5.3 How the numbers are produced

O1 to O8 come from the same Microsoft Graph data the IAM projects already read. They are the
candidates for an automated control check (`Test-IsmsControls.ps1`, next step of this repository).
