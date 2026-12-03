# 7. Regulatory mapping

ISO/IEC 27001:2022 clause 4.2; Annex A 5.31

NordGrid is a German electricity network operator, so three sets of rules apply besides ISO 27001.
This page shows where each requirement is met, so one set of controls serves all of them.

## 7.1 Requirements register

| Source | What it requires from NordGrid | Where it is met |
|---|---|---|
| **EnWG § 11 (1a), IT security catalogue of the Federal Network Agency (BNetzA)** | Network operators run an ISMS based on ISO/IEC 27001 for the systems needed for safe grid operation, and have it certified | This ISMS; certification planned (decision D6 in the [management review](06-management-review-2026-12.md)); OT covered by the separate grid scope |
| **NIS2 (EU 2022/2555), German implementation in the BSI Act** | Risk-management measures (Art. 21), incident reporting (Art. 23), management approval and training (Art. 20) | Table 7.2; incident deadlines in [02 Leadership and roles](02-leadership-and-roles.md) |
| **GDPR** | Security of processing (Art. 32), breach notification within 72 hours (Art. 33) | Access control to HR data (R13), classification, logging |

## 7.2 NIS2 Article 21(2) measures

| NIS2 measure | ISO/IEC 27001:2022 Annex A | NordGrid evidence |
|---|---|---|
| (a) Risk analysis and information system security policies | 5.1, clause 6.1 | [Policies](../policies), [risk register](risk-register.md) |
| (b) Incident handling | 5.24 to 5.28, 6.8 | Logging and monitoring policy; SOC |
| (c) Business continuity, backup, disaster recovery, crisis management | 5.29, 5.30, 8.13, 8.14 | Break-glass accounts (lab); backups (design) |
| (d) Supply chain security | 5.19 to 5.22 | Guest and supplier access reviewed quarterly (lab) |
| (e) Security in acquisition, development and maintenance, including vulnerability handling | 8.8, 8.25 to 8.29, 8.32 | IAM code tested in CI, -WhatIf before changes (lab) |
| (f) Assessing the effectiveness of measures | 5.35, 5.36, clauses 9.1 to 9.3 | [Objectives and metrics](05-objectives-and-metrics.md), [internal audit](../audits/internal-audit-2026-12.md) |
| (g) Basic cyber hygiene and training | 6.3, 8.7, 8.8 | Awareness programme (design) |
| (h) Cryptography and encryption | 8.24 | TLS, disk encryption (design) |
| (i) Human resources security, access control, asset management | 5.9, 5.15 to 5.18, 6.1 to 6.5 | JML automation, access review, NHI inventory (lab) |
| (j) Multi-factor authentication, secured communications, secured emergency communications | 8.5, 5.14 | Conditional Access MFA policies (validated offline) |

The **identity measures, (i) and (j)**, are where the lab has real, tested evidence.

## 7.3 BSI IT-Grundschutz modules

Many German companies and authorities use the BSI IT-Grundschutz-Kompendium alongside or instead of
ISO 27001. The matching modules:

| IT-Grundschutz module | Topic | ISO/IEC 27001:2022 Annex A |
|---|---|---|
| ISMS.1 | Security management | Clauses 4 to 10 |
| ORP.4 | Identity and authorisation management | 5.15 to 5.18, 8.2, 8.5 |
| ORP.2 | Personnel | 6.1 to 6.6 |
| ORP.3 | Awareness and training | 6.3 |
| OPS.1.1.5 | Logging | 8.15 |
| OPS.2.2 | Cloud usage | 5.23 |
| DER.1 | Detection of security events | 8.16 |
| DER.2.1 | Handling security incidents | 5.24 to 5.28 |
| CON.3 | Backup concept | 8.13 |
| APP.2.2 | Active Directory Domain Services | 5.15, 8.2, 8.5 |

## 7.4 Note

This mapping is the author's own reading of the requirements for a fictional company. It is not
legal advice. Check the current text of the laws and the BNetzA catalogue before relying on it.
