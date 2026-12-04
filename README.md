# ISO 27001 ISMS for NordGrid GmbH

An information security management system (ISMS) based on **ISO/IEC 27001:2022** for **NordGrid
GmbH**, a fictional German electricity network operator. It covers the whole management cycle:
context and scope, risk assessment, Statement of Applicability, policies, objectives, internal audit
and management review.

What makes it different from a template: **the identity controls are real.** NordGrid exists as a
Microsoft Entra ID lab tenant where I built and ran an IAM programme (joiner-mover-leaver automation,
Conditional Access, access reviews, application identity inventory). This ISMS uses that work as
evidence, and its internal audit findings come from the real tenant.

## Why an energy company

Electricity network operators in Germany must run an ISO 27001-based ISMS under the IT security
catalogue of the Federal Network Agency (EnWG § 11 (1a)), and NIS2 adds risk-management and
reporting duties. So for NordGrid, ISO 27001 is a legal requirement, not a nice-to-have.

## The ISMS at a glance

| Step | Document | ISO 27001 clause |
|---|---|---|
| Context and scope | [01 Context and scope](docs/01-context-and-scope.md) | 4 |
| Leadership and roles | [02 Leadership and roles](docs/02-leadership-and-roles.md) | 5 |
| Risk method | [03 Risk method](docs/03-risk-method.md) | 6.1.2 |
| Asset inventory | [register/asset-inventory.csv](register/asset-inventory.csv) | 6.1.2, A 5.9 |
| Risk register | [docs/risk-register.md](docs/risk-register.md) | 6.1.2, 8.2 |
| Risk treatment plan | [04 Risk treatment plan](docs/04-risk-treatment-plan.md) | 6.1.3, 8.3 |
| Statement of Applicability | [docs/statement-of-applicability.md](docs/statement-of-applicability.md) | 6.1.3 d |
| Policies | [Information security](policies/information-security-policy.md), [access control](policies/access-control-policy.md), [authentication](policies/authentication-policy.md), [logging and monitoring](policies/logging-and-monitoring-policy.md) | 5.2, A 5.1 |
| Objectives and metrics | [05 Objectives and metrics](docs/05-objectives-and-metrics.md) | 6.2, 9.1 |
| Internal audit | [Internal audit 2026-12](audits/internal-audit-2026-12.md) | 9.2, 10.2 |
| Management review | [06 Management review](docs/06-management-review-2026-12.md) | 9.3 |
| NIS2, BSI, GDPR | [07 Regulatory mapping](docs/07-regulatory-mapping.md) | 4.2, A 5.31 |

## Results

| | |
|---|---|
| Risks | 15 risks; **1 Critical and 12 High** before treatment, **0 Critical and 3 High** after |
| Statement of Applicability | 93 controls: 12 implemented and 17 partly implemented in the lab, 10 documented, 54 applicable but outside the lab |
| Internal audit | 5 conforming, **3 minor nonconformities**, 3 observations, all from the real tenant |
| Objectives | 5 of 8 met at the audit; **7 of 8 after treatment**, measured by the automated check |

The three nonconformities are real: 5 users without MFA (Conditional Access needs a licence), a
tenant-wide admin consent for a powerful app, and only one break-glass account. NC-2 and NC-3 were
closed on 4 December 2026 and NC-1 corrected, each verified by re-running the control check.

## Where the evidence comes from

| IAM project | ISMS controls (Annex A) |
|---|---|
| [Joiner-mover-leaver automation](https://github.com/HassanNadeemCyberSec/entra-id-jml-automation) | 5.16, 6.5, 8.3 |
| [Conditional Access framework](https://github.com/HassanNadeemCyberSec/entra-id-conditional-access-framework) | 8.5, 5.23, 8.9 |
| [Access review](https://github.com/HassanNadeemCyberSec/entra-id-access-review) | 5.18, 5.3, 8.2 |
| [Non-human identity inventory](https://github.com/HassanNadeemCyberSec/entra-id-nonhuman-identity-inventory) | 5.17, 5.9, 5.23 |
| [AD vs Entra ID vs Okta](https://github.com/HassanNadeemCyberSec/iam-platform-comparison) | 8.22, 8.27 |

## Registers as data

The risk register, asset inventory and Statement of Applicability are CSV files in
[`register/`](register): they open in Excel and are easy to update. A script renders them as the
markdown pages above and checks them:

```powershell
.\scripts\Export-IsmsRegisters.ps1      # CSV -> docs/risk-register.md, docs/statement-of-applicability.md
Invoke-Pester .\tests                   # checks the registers and the control-check logic (67 tests)
```

The tests check, for example, that every score equals likelihood x impact, that High risks are never
simply retained, that the SoA has exactly 93 controls, and that every control a risk relies on is
applicable in the SoA.

## Automated control checks

The objectives O1 to O8 are not just written down: [`Test-IsmsControls.ps1`](scripts/Test-IsmsControls.ps1)
measures them against the tenant through Microsoft Graph, using **read-only** permissions.

| # | Objective | What the script checks | Annex A |
|---|---|---|---|
| O1 | Every user signs in with MFA | Enabled accounts with an MFA method (a password alone does not count) | 5.17, 8.5 |
| O2 | Admin access is minimal | Permanent Global Administrators, break-glass not counted; also groups or apps holding the role | 8.2 |
| O3 | Leavers lose access at once | HR leavers (terminated or end date passed) whose account is still enabled | 5.11, 5.18 |
| O4 | Access is reviewed on time | Access review items decided within 14 days of the campaign | 5.18 |
| O5 | No orphan accounts | Enabled accounts with no HR record, except approved exceptions | 5.16 |
| O6 | Credentials are short-lived | App secrets valid over 6 months, certificates over 12 months | 5.17 |
| O7 | No expired credentials | Expired secrets or certificates still registered; warns 30 days ahead | 5.17 |
| O8 | Emergency access is ready | Break-glass accounts that are enabled, excluded from every enforced Conditional Access policy and tested in the last 6 months | 5.29, 8.2 |

```powershell
.\scripts\Test-IsmsControls.ps1 -Simulate                       # sample tenant, no sign-in
.\scripts\Test-IsmsControls.ps1 -TenantId <tenant-id>           # live tenant, read-only
.\scripts\Test-IsmsControls.ps1 -TenantId <tenant-id> -AccessReviewPath <campaign folder> -FailOnNotMet
```

Each run writes `reports/IC-<date>-<time>/control-check.md`, `results.csv` and `results.json` as evidence
for the SoA and the management review. Targets, exceptions and the objective-to-control mapping are in
[`config/control-checks.json`](config/control-checks.json); break-glass tests are recorded in
[`register/breakglass-tests.csv`](register/breakglass-tests.csv). If the script cannot read something
(for example Conditional Access policies without a licence), it says "not verified" instead of passing
the check.

Simulated run (the sample tenant mirrors the first lab measurement):

```
#   Objective                                 Result    Target    Status
O1  Every user signs in with MFA              44%       100%      Not met
O2  Admin access is minimal                   1         1 to 2    Met
O3  Leavers lose access at once               0         0         Met
O4  Access is reviewed on time                100%      100%      Met
O5  No orphan accounts                        0         0         Met
O6  Application credentials are short-lived   1         0         Not met
      NordGrid-HR-Sync: secret valid 731 days (limit 180)
O7  No expired credentials left behind        0         0         Met
      NordGrid-Legacy-Reporting: secret expires 2026-12-13 (warning)
O8  Emergency access is ready                 1         2         Not met
5 met, 3 not met, 0 not measured
```

## Honest scope

- NordGrid and its people are fictional. The **identity controls and audit findings** come from a
  real Entra ID lab tenant; other controls (physical security, backups, endpoint protection) are
  described but not operated, and are marked **Not in lab** in the SoA.
- Control titles are short references; the ISO standard itself is not reproduced. All text is my
  own.
- A portfolio ISMS is not a certification. It shows how I would build and run one.
