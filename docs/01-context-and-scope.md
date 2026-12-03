# 1. Context and scope

ISO/IEC 27001:2022 clauses 4.1 to 4.4

## 1.1 The organisation

**NordGrid GmbH** is a fictional electricity distribution network operator (Verteilnetzbetreiber)
based in Berlin. It has about 250 employees in IT, HR, Finance, Sales and Grid Operations, and it
runs its office IT on Microsoft 365 and Microsoft Entra ID, with an on-premises Active Directory.
Grid control systems (OT) run in a separate network.

The company exists as a real Microsoft Entra ID lab tenant. The identity controls in this ISMS were
built and tested there (see [IAM evidence](#15-where-the-evidence-comes-from)).

## 1.2 Internal and external issues (4.1)

| Type | Issue | Effect on the ISMS |
|---|---|---|
| External | NordGrid operates part of the power grid, which is critical infrastructure | Outages affect the public; attacks on energy operators are increasing |
| External | Network operators in Germany must run an ISMS under the IT security catalogue of the Federal Network Agency (§ 11 (1a) EnWG) | ISO 27001 certification is a legal requirement, not a choice |
| External | NIS2, implemented in Germany through the NIS2 implementation act amending the BSI Act | Risk-management measures, incident reporting to the BSI, management liability |
| External | GDPR | Personal data of employees and customers must be protected (Art. 32) |
| Internal | Move from on-premises AD to cloud identity (Entra ID) | Identity becomes the main security boundary |
| Internal | Small IT team, high reliance on automation | Processes must be documented and tested so they do not depend on one person |
| Internal | Free/low licence tier in the lab | Some Microsoft controls (Conditional Access, PIM, access reviews) need paid licences |

## 1.3 Interested parties (4.2)

| Party | What they need from NordGrid | How the ISMS addresses it |
|---|---|---|
| Federal Network Agency (BNetzA) | Certified ISMS under the IT security catalogue | This ISMS, certification audit |
| BSI | Incident reports, NIS2 measures | Incident process, [regulatory mapping](07-regulatory-mapping.md) |
| Customers and the public | Reliable power, protection of their data | Risk treatment, GDPR controls |
| Employees | Fair use of their personal data, working access from day one | JML automation, access control policy |
| Management | Low risk, proof of compliance, controlled costs | Risk register, management review |
| Suppliers and consultants | Clear rules for their access | Supplier access in the access control policy |
| Auditors | Evidence that controls work | SoA with evidence links, internal audit |

## 1.4 Scope (4.3)

**In scope:** information security of NordGrid's corporate IT and identity services at the Berlin
head office:

- Microsoft Entra ID tenant (users, groups, roles, applications, Conditional Access)
- Microsoft 365 services used by staff
- On-premises Active Directory for office systems
- The identity and access processes: joiner-mover-leaver, access reviews, privileged access,
  application identities
- IAM automation code and its GitHub repositories
- Supporting HR, Finance, Sales and IT processes that use these services

**Out of scope:** grid control systems (OT) and the separate OT Active Directory. They are covered by
a separate ISMS scope run by Grid Operations, as required by the IT security catalogue. The
interface between the two scopes (no identity sync from IT to OT) is in scope.

**Why this scope:** identity is the control that every other system depends on, and it is where
the portfolio has real, tested evidence. A real network operator would include grid operations in
its certification scope.

## 1.5 Where the evidence comes from

The controls marked **Lab** in the [Statement of Applicability](../register/statement-of-applicability.csv)
were built and run in the NordGrid tenant:

| Repository | ISMS controls it provides evidence for |
|---|---|
| [entra-id-jml-automation](https://github.com/HassanNadeemCyberSec/entra-id-jml-automation) | 5.16 Identity management, 6.5 Responsibilities after termination, 8.3 Information access restriction |
| [entra-id-conditional-access-framework](https://github.com/HassanNadeemCyberSec/entra-id-conditional-access-framework) | 8.5 Secure authentication, 5.23 Cloud services, 8.9 Configuration management |
| [entra-id-access-review](https://github.com/HassanNadeemCyberSec/entra-id-access-review) | 5.18 Access rights, 5.3 Segregation of duties, 8.2 Privileged access rights |
| [entra-id-nonhuman-identity-inventory](https://github.com/HassanNadeemCyberSec/entra-id-nonhuman-identity-inventory) | 5.17 Authentication information, 5.9 Inventory, 5.23 Cloud services |
| [iam-platform-comparison](https://github.com/HassanNadeemCyberSec/iam-platform-comparison) | 8.22 Segregation of networks (IT/OT identity separation), 8.27 Secure architecture |

## 1.6 The ISMS processes (4.4)

```
 Plan   context and scope > risk assessment > risk treatment > Statement of Applicability
 Do     policies > controls (IAM automation, access reviews, MFA) > awareness
 Check  metrics and automated control checks > internal audit > management review
 Act    nonconformities > corrective actions > update risks and controls
```

| Document | Clause |
|---|---|
| [02 Leadership and roles](02-leadership-and-roles.md) | 5.1 to 5.3 |
| [03 Risk method](03-risk-method.md) | 6.1.2, 8.2 |
| [Risk register](../register/risk-register.csv) and [04 Risk treatment plan](04-risk-treatment-plan.md) | 6.1.3, 8.3 |
| [Statement of Applicability](../register/statement-of-applicability.csv) | 6.1.3 d |
| [05 Objectives and metrics](05-objectives-and-metrics.md) | 6.2, 9.1 |
| [Policies](../policies) | 5.2, Annex A 5.1 |
| [Internal audit](../audits/internal-audit-2026-12.md) | 9.2, 10.2 |
| [06 Management review](06-management-review-2026-12.md) | 9.3 |
| [07 Regulatory mapping](07-regulatory-mapping.md) | 4.2, Annex A 5.31 |
