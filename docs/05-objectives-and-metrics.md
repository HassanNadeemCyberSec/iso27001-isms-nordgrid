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

## 5.3 First automated measurement (lab tenant, 4 December 2026)

First run of `Test-IsmsControls.ps1` against the live tenant, read-only, with access review
campaign AR-2026-12-03 as input. Result: **5 of 8 met**, the same objectives as the manual measurement,
but the script found more detail.

| # | Result | Target met? | What the script found |
|---|---|---|---|
| O1 | 25% (2 of 8 enabled accounts) | No | 6 accounts without a registered method: 5 lab users who never signed in, and the tenant owner account, which signs in with a personal Microsoft account whose MFA is managed outside the tenant; action T5 |
| O2 | 1 | Yes | NordGrid Admin; break-glass not counted |
| O3 | 0 | Yes | 2 leavers in HR, both disabled |
| O4 | 100% | Yes | 24 of 24 items decided on time |
| O5 | 0 | Yes | 3 approved exceptions (break-glass, admin, tenant owner) |
| O6 | 3 credentials | No | NordGrid-HR-Sync secret valid 730 days, and **two 12-month secrets on NordGrid-Automation-Runbook that the manual measurement missed**; action T6 |
| O7 | 0 | Yes | Warning: NordGrid-Legacy-Reporting secret expires on 13 December |
| O8 | 0 of 2 | No | One break-glass account, no recorded test; no Conditional Access policies are enforced (no licence), so no exclusion is needed yet; action T2 |

The O6 result shows why the check is automated: a person summarising an inventory report counted one
long-lived app credential, the script counted three.

## 5.4 Re-measurement after treatment (lab tenant, 4 December 2026)

The same day, actions T1, T2 and T5 were carried out and all app secrets were rotated to 6 months
(policy AU-10). The second run of `Test-IsmsControls.ps1` measured the effect: **7 of 8 met** (before: 5 of 8).

| # | Before | After | What changed |
|---|---|---|---|
| O1 | 25% | 88% (8 of 9) | Five lab users registered Microsoft Authenticator themselves after a password reset (T5). Not met only because of the tenant owner account (see below) |
| O2 | 1 | 1 | Unchanged |
| O3 | 0 | 0 | Unchanged |
| O4 | 100% | 100% | Unchanged |
| O5 | 0 | 0 | The new break-glass account is an approved exception |
| O6 | 3 | **0** | HR-Sync and Automation-Runbook secrets replaced with 6-month secrets, old ones deleted |
| O7 | 0 (1 warning) | 0 | Legacy-Reporting secret rotated before it expired on 13 December |
| O8 | 0 of 2 | **2 of 2** | Second break-glass account created (T2); both tested and recorded in [register/breakglass-tests.csv](../register/breakglass-tests.csv) |

**Remaining gap in O1:** the tenant owner signs in with a personal Microsoft account. Its MFA is
managed by Microsoft, outside the tenant, so the tenant cannot see or enforce it, and the check
correctly does not count it. The account holds no admin role since the access review. Options for the
next management review: move ownership to an organisational account and remove it, or accept and
document the exception.

**Measurement fix found on the way:** an admin added a phone number to one user, but SMS is disabled
in the tenant's authentication methods policy, so the method could not be used. The first version of
the check would have counted it. The check now reads the authentication methods policy and only counts
methods the tenant allows. The phone number was removed again.

## 5.5 How the numbers are produced

O1 to O8 come from the same Microsoft Graph data the IAM projects already read, and are measured
automatically by [`scripts/Test-IsmsControls.ps1`](../scripts/Test-IsmsControls.ps1) (read-only). Each
run writes a dated evidence folder (`reports/IC-<date>-<time>/`) with the result, target and failing items per
objective. This delivers management review decision D4. Targets and exceptions are set in
[`config/control-checks.json`](../config/control-checks.json).

O9 and O10 need records outside the tenant (incident tickets, training system) and are still
measured by hand.
