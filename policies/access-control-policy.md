# Access control policy

| | |
|---|---|
| Owner | CISO; operated by the IAM team |
| Version | 1.0, December 2026 |
| ISO/IEC 27001:2022 Annex A | 5.3, 5.15, 5.16, 5.18, 5.19, 6.5, 8.2, 8.3 |

## 1. Rules

| # | Rule | How it is done in NordGrid | Evidence |
|---|---|---|---|
| AC-1 | The HR system is the source of truth for who works at NordGrid | `Invoke-JML.ps1` reads the HR file and matches people by employee ID | [JML automation](https://github.com/HassanNadeemCyberSec/entra-id-jml-automation) |
| AC-2 | Access is given through role groups, never directly to a person | Baseline group GRP-AllStaff plus two groups per department | `config/access_mapping.json` |
| AC-3 | Joiners get access on their start date, not before | Future start dates are skipped | JML audit log |
| AC-4 | Movers lose old access when they gain new access | Old department groups are removed in the same run | JML audit log |
| AC-5 | Leavers are disabled and their sessions revoked on their last day | Disable, revoke sessions, remove groups; account kept for retention | JML audit log |
| AC-6 | Disabled accounts are never re-enabled without HR and manager approval | Rehires are flagged, not enabled | JML audit log |
| AC-7 | Access is reviewed every quarter; admin roles by the CISO | Access review campaign, one file per reviewer | [Access review](https://github.com/HassanNadeemCyberSec/entra-id-access-review) |
| AC-8 | Every Remove decision is carried out within 5 working days | `Complete-AccessReview.ps1` with evidence report | remediation-log.csv |
| AC-9 | No one holds conflicting duties (for example HR and Finance payroll) | Rule AR-007 flags conflicts | findings.csv |
| AC-10 | At most 2 permanent Global Administrators plus 2 emergency accounts | Rule AR-012; guard keeps at least 2 | Access review report |
| AC-11 | Admins use a separate admin account, never their daily account | Rule AR-008 | Access review report |
| AC-12 | Guests and suppliers have an owner and an end date | Rule AR-014; reviewed every quarter | Access review report |
| AC-13 | Every application identity has two owners and only the permissions it needs | Non-human identity inventory, rules NHI-001 to NHI-014 | [NHI inventory](https://github.com/HassanNadeemCyberSec/entra-id-nonhuman-identity-inventory) |
| AC-14 | Only administrators may give admin consent to applications | User consent restricted; admin consent workflow | Tenant settings |

## 2. Exceptions

An exception needs the asset owner's and the CISO's approval, a written reason and an end date.
Expired exceptions are flagged by rule AR-015 and removed.

## 3. Measures

See [05 Objectives and metrics](../docs/05-objectives-and-metrics.md): leaver disabled within 1 day,
access reviews completed on time, number of Global Administrators.
