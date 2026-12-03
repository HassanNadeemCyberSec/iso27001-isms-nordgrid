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
| Objectives | 5 of 8 measured objectives met |

The three nonconformities are real: 5 users without MFA (Conditional Access needs a licence), a
tenant-wide admin consent for a powerful app, and only one break-glass account.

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
Invoke-Pester .\tests                   # checks scores, levels, the 93 controls, and links between them
```

The tests check, for example, that every score equals likelihood x impact, that High risks are never
simply retained, that the SoA has exactly 93 controls, and that every control a risk relies on is
applicable in the SoA.

## Honest scope

- NordGrid and its people are fictional. The **identity controls and audit findings** come from a
  real Entra ID lab tenant; other controls (physical security, backups, endpoint protection) are
  described but not operated, and are marked **Not in lab** in the SoA.
- Control titles are short references; the ISO standard itself is not reproduced. All text is my
  own.
- A portfolio ISMS is not a certification. It shows how I would build and run one.
