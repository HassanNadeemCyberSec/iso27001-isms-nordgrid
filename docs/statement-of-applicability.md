# Statement of Applicability

ISO/IEC 27001:2022 Annex A, 93 controls. Generated from [register/statement-of-applicability.csv](../register/statement-of-applicability.csv) by `scripts/Export-IsmsRegisters.ps1`.

**Status:** Implemented / Partial = operated in the NordGrid lab tenant; Documented = written policy or design in this repository; Not in lab = applies to NordGrid, described but not simulated in the lab.
Control titles are short references only; the full control text is in the ISO standard.

| Theme | Controls | Implemented | Partial | Documented | Not in lab |
|---|---|---|---|---|---|
| Organizational | 37 | 4 | 9 | 8 | 16 |
| People | 8 | 1 | 1 | 0 | 6 |
| Physical | 14 | 0 | 0 | 0 | 14 |
| Technological | 34 | 7 | 7 | 2 | 18 |
| **Total** | **93** | **12** | **17** | **10** | **54** |

## Organizational controls

| Control | Applies | Why (risks / requirement) | Status | How NordGrid does it | Evidence |
|---|---|---|---|---|---|
| 5.1 Policies for information security | Yes | Baseline; NIS2 | Documented | Information security policy and three topic policies, approved by management | policies/ |
| 5.2 Information security roles and responsibilities | Yes | Baseline | Documented | Roles and RACI for ISMS activities | docs/02-leadership-and-roles.md |
| 5.3 Segregation of duties | Yes | R03 R13 | Partial | Conflicting group combinations flagged in every access review (rule AR-007) | [entra-id-access-review](https://github.com/HassanNadeemCyberSec/entra-id-access-review) |
| 5.4 Management responsibilities | Yes | NIS2 | Documented | Management approves policies, accepts risks, chairs the management review | docs/06-management-review-2026-12.md |
| 5.5 Contact with authorities | Yes | NIS2; EnWG | Documented | BSI, BNetzA, data protection authority, police listed with deadlines | docs/02-leadership-and-roles.md |
| 5.6 Contact with special interest groups | Yes | Baseline | Not in lab | Membership of UP KRITIS and Allianz für Cyber-Sicherheit planned | docs/02-leadership-and-roles.md |
| 5.7 Threat intelligence | Yes | R01 R07 | Not in lab | SOC uses vendor and CERT feeds for identity attacks and ransomware |  |
| 5.8 Information security in project management | Yes | Baseline | Not in lab | Security checklist at project start and go-live |  |
| 5.9 Inventory of information and other associated assets | Yes | Baseline | Partial | Asset inventory; application identities inventoried automatically | register/asset-inventory.csv; [entra-id-nonhuman-identity-inventory](https://github.com/HassanNadeemCyberSec/entra-id-nonhuman-identity-inventory) |
| 5.10 Acceptable use of information and other associated assets | Yes | R14 | Documented | Acceptable use section in the information security policy | policies/information-security-policy.md |
| 5.11 Return of assets | Yes | R02 | Partial | Leaver accounts disabled automatically; device return on the HR leaver checklist | [entra-id-jml-automation](https://github.com/HassanNadeemCyberSec/entra-id-jml-automation) |
| 5.12 Classification of information | Yes | R13 | Documented | Four classes: Public, Internal, Confidential, Strictly confidential | policies/information-security-policy.md |
| 5.13 Labelling of information | Yes | R13 | Not in lab | Microsoft 365 sensitivity labels matching the four classes (needs licence) |  |
| 5.14 Information transfer | Yes | R13 | Not in lab | Confidential information encrypted when sent outside NordGrid | policies/information-security-policy.md |
| 5.15 Access control | Yes | R01 R03 R08 R13 | Implemented | Access control policy; role-based groups; least privilege | policies/access-control-policy.md; [entra-id-jml-automation](https://github.com/HassanNadeemCyberSec/entra-id-jml-automation) |
| 5.16 Identity management | Yes | R02 | Implemented | HR-driven joiner-mover-leaver automation, one identity per person matched by employee ID | [entra-id-jml-automation](https://github.com/HassanNadeemCyberSec/entra-id-jml-automation) |
| 5.17 Authentication information | Yes | R01 R04 R11 | Partial | One-time passwords changed at first sign-in; app credential lifetime and consent checked by the inventory | policies/authentication-policy.md; [entra-id-nonhuman-identity-inventory](https://github.com/HassanNadeemCyberSec/entra-id-nonhuman-identity-inventory) |
| 5.18 Access rights | Yes | R02 R03 R09 | Implemented | Quarterly access review with reviewer decisions, safety guards and evidence; first live campaign 2026-12-03 | [entra-id-access-review](https://github.com/HassanNadeemCyberSec/entra-id-access-review) |
| 5.19 Information security in supplier relationships | Yes | R09 | Partial | Guest and supplier accounts need a sponsor and end date; reviewed quarterly (rule AR-014) | [entra-id-access-review](https://github.com/HassanNadeemCyberSec/entra-id-access-review) |
| 5.20 Addressing information security within supplier agreements | Yes | R09 | Not in lab | Security and incident-notification clauses in supplier contracts |  |
| 5.21 Managing information security in the ICT supply chain | Yes | R04 NIS2 | Not in lab | Security questionnaire for ICT suppliers before contract |  |
| 5.22 Monitoring, review and change management of supplier services | Yes | R09 | Not in lab | Yearly review of critical suppliers |  |
| 5.23 Information security for use of cloud services | Yes | R04 R11 | Partial | Entra ID configured as code; application permissions and consents inventoried | [entra-id-conditional-access-framework](https://github.com/HassanNadeemCyberSec/entra-id-conditional-access-framework); [entra-id-nonhuman-identity-inventory](https://github.com/HassanNadeemCyberSec/entra-id-nonhuman-identity-inventory) |
| 5.24 Information security incident management planning and preparation | Yes | NIS2 | Not in lab | Incident response plan with BSI reporting deadlines | docs/02-leadership-and-roles.md |
| 5.25 Assessment and decision on information security events | Yes | R10 | Not in lab | SOC triage criteria for events |  |
| 5.26 Response to information security incidents | Yes | R01 R10 | Not in lab | Compromised-account playbook: disable, revoke sessions, reset, investigate | policies/logging-and-monitoring-policy.md |
| 5.27 Learning from information security incidents | Yes | Baseline | Not in lab | Post-incident review feeds the risk register |  |
| 5.28 Collection of evidence | Yes | R10 | Not in lab | Log export with integrity protection for investigations | policies/logging-and-monitoring-policy.md |
| 5.29 Information security during disruption | Yes | R06 | Partial | Break-glass account excluded from all Conditional Access policies | [entra-id-conditional-access-framework](https://github.com/HassanNadeemCyberSec/entra-id-conditional-access-framework) |
| 5.30 ICT readiness for business continuity | Yes | R07 | Not in lab | Recovery objectives and restore tests for critical services |  |
| 5.31 Legal, statutory, regulatory and contractual requirements | Yes | NIS2; EnWG; GDPR | Documented | Register of requirements and mapping to controls | docs/07-regulatory-mapping.md |
| 5.32 Intellectual property rights | Yes | Baseline | Not in lab | Software licence management |  |
| 5.33 Protection of records | Yes | R10 | Partial | IAM logs and access review evidence kept 3 years; review evidence is read back to rebuild the before state | [entra-id-access-review](https://github.com/HassanNadeemCyberSec/entra-id-access-review) |
| 5.34 Privacy and protection of PII | Yes | R13 GDPR | Partial | HR data only through GRP-App-HRIS; personal data redacted from published evidence | [entra-id-jml-automation](https://github.com/HassanNadeemCyberSec/entra-id-jml-automation) |
| 5.35 Independent review of information security | Yes | EnWG | Not in lab | Certification audit by an accredited body |  |
| 5.36 Compliance with policies, rules and standards for information security | Yes | Baseline | Documented | Internal audit; automated control checks (planned in this repo) | audits/internal-audit-2026-12.md |
| 5.37 Documented operating procedures | Yes | R15 | Implemented | Runbooks in every IAM repository README, with safe test modes | IAM repositories |

## People controls

| Control | Applies | Why (risks / requirement) | Status | How NordGrid does it | Evidence |
|---|---|---|---|---|---|
| 6.1 Screening | Yes | Baseline | Not in lab | Background checks for roles with privileged or OT access |  |
| 6.2 Terms and conditions of employment | Yes | Baseline | Not in lab | Security duties in employment contracts |  |
| 6.3 Information security awareness, education and training | Yes | R14 NIS2 | Not in lab | Yearly awareness training, phishing simulation; management training (NIS2) |  |
| 6.4 Disciplinary process | Yes | Baseline | Not in lab | HR disciplinary process for policy breaches | policies/information-security-policy.md |
| 6.5 Responsibilities after termination or change of employment | Yes | R02 R03 | Implemented | Leaver and mover access removed automatically; disabled accounts never re-enabled without approval | [entra-id-jml-automation](https://github.com/HassanNadeemCyberSec/entra-id-jml-automation) |
| 6.6 Confidentiality or non-disclosure agreements | Yes | Baseline | Not in lab | NDAs for staff and suppliers |  |
| 6.7 Remote working | Yes | R01 R14 | Partial | MFA and country restriction designed as Conditional Access policies, validated offline | [entra-id-conditional-access-framework](https://github.com/HassanNadeemCyberSec/entra-id-conditional-access-framework) |
| 6.8 Information security event reporting | Yes | R10 | Not in lab | Report button and SOC hotline |  |

## Physical controls

| Control | Applies | Why (risks / requirement) | Status | How NordGrid does it | Evidence |
|---|---|---|---|---|---|
| 7.1 Physical security perimeters | Yes | R07 | Not in lab | Head office and data centre room with controlled perimeter |  |
| 7.2 Physical entry | Yes | R07 | Not in lab | Badge access, visitor log |  |
| 7.3 Securing offices, rooms and facilities | Yes | Baseline | Not in lab | Locked server and network rooms |  |
| 7.4 Physical security monitoring | Yes | Baseline | Not in lab | CCTV and alarm for the data centre room |  |
| 7.5 Protecting against physical and environmental threats | Yes | R07 | Not in lab | Fire suppression, flood sensors |  |
| 7.6 Working in secure areas | Yes | Baseline | Not in lab | Rules for work in the data centre room |  |
| 7.7 Clear desk and clear screen | Yes | R13 | Not in lab | Screen lock after 10 minutes; clear desk rule |  |
| 7.8 Equipment siting and protection | Yes | Baseline | Not in lab | Servers in racks in the data centre room |  |
| 7.9 Security of assets off-premises | Yes | R13 | Not in lab | Laptop disk encryption, no Strictly confidential data on private devices |  |
| 7.10 Storage media | Yes | R13 | Not in lab | USB storage blocked by default |  |
| 7.11 Supporting utilities | Yes | R07 | Not in lab | UPS and generator for the data centre room |  |
| 7.12 Cabling security | Yes | Baseline | Not in lab | Network cabling in closed ducts |  |
| 7.13 Equipment maintenance | Yes | Baseline | Not in lab | Maintenance contracts for data centre equipment |  |
| 7.14 Secure disposal or re-use of equipment | Yes | R13 | Not in lab | Certified wiping and destruction |  |

## Technological controls

| Control | Applies | Why (risks / requirement) | Status | How NordGrid does it | Evidence |
|---|---|---|---|---|---|
| 8.1 User endpoint devices | Yes | R07 R14 | Not in lab | Managed laptops; compliant-device requirement for sensitive apps |  |
| 8.2 Privileged access rights | Yes | R01 R04 R11 | Implemented | At most 2 Global Administrators plus break-glass; admin roles reviewed by the CISO; personal account removed from Global Administrator on 2026-12-03 | [entra-id-access-review](https://github.com/HassanNadeemCyberSec/entra-id-access-review) |
| 8.3 Information access restriction | Yes | R03 R13 | Implemented | Application access only through GRP-App-* groups derived from the HR department | [entra-id-jml-automation](https://github.com/HassanNadeemCyberSec/entra-id-jml-automation) |
| 8.4 Access to source code | Yes | R04 R15 | Implemented | IAM code in GitHub; no secrets or tenant data committed; tokens read from environment variables | IAM repositories |
| 8.5 Secure authentication | Yes | R01 R05 R14 | Partial | Conditional Access for MFA, legacy-auth block and country restriction designed and validated; deployment needs Entra ID P1 | [entra-id-conditional-access-framework](https://github.com/HassanNadeemCyberSec/entra-id-conditional-access-framework) |
| 8.6 Capacity management | Yes | Baseline | Not in lab | Capacity monitoring for on-premises servers |  |
| 8.7 Protection against malware | Yes | R07 | Not in lab | EDR on all endpoints and servers |  |
| 8.8 Management of technical vulnerabilities | Yes | R07 | Not in lab | Monthly scanning; critical patches within 14 days |  |
| 8.9 Configuration management | Yes | R12 | Partial | Conditional Access policies kept as JSON in Git with validation tests | [entra-id-conditional-access-framework](https://github.com/HassanNadeemCyberSec/entra-id-conditional-access-framework) |
| 8.10 Information deletion | Yes | R13 GDPR | Not in lab | Disabled leaver accounts deleted after the retention period |  |
| 8.11 Data masking | Yes | R13 | Partial | Tenant ID, emails and personal account names redacted from published evidence | IAM repositories |
| 8.12 Data leakage prevention | Yes | R13 | Not in lab | DLP rules for Confidential data in Microsoft 365 |  |
| 8.13 Information backup | Yes | R07 R12 | Not in lab | Daily backups, offline copy, quarterly restore test |  |
| 8.14 Redundancy of information processing facilities | Yes | R07 | Not in lab | Redundant domain controllers; cloud services with Microsoft SLA |  |
| 8.15 Logging | Yes | R10 | Partial | Entra ID audit and sign-in logs; IAM action logs and review evidence; export to SIEM planned (free tier keeps 7 days) | policies/logging-and-monitoring-policy.md; [entra-id-jml-automation](https://github.com/HassanNadeemCyberSec/entra-id-jml-automation) |
| 8.16 Monitoring activities | Yes | R10 | Not in lab | SOC alerts for break-glass sign-ins, new admins, new app credentials | policies/logging-and-monitoring-policy.md |
| 8.17 Clock synchronization | Yes | R10 | Not in lab | All systems use a trusted time source |  |
| 8.18 Use of privileged utility programs | Yes | R01 | Not in lab | Admin tools only on privileged access workstations |  |
| 8.19 Installation of software on operational systems | Yes | R07 | Not in lab | Only approved software, installed by IT |  |
| 8.20 Networks security | Yes | R05 R07 | Not in lab | Firewalls and segmentation of office network |  |
| 8.21 Security of network services | Yes | R07 | Not in lab | Security requirements for network service providers |  |
| 8.22 Segregation of networks | Yes | R08 | Documented | IT and OT separated; separate OT forest with no identity sync or trust | [iam-platform-comparison](https://github.com/HassanNadeemCyberSec/iam-platform-comparison) |
| 8.23 Web filtering | Yes | R07 | Not in lab | Web filtering of known malicious sites |  |
| 8.24 Use of cryptography | Yes | R13 | Not in lab | TLS for all services, disk encryption on laptops |  |
| 8.25 Secure development life cycle | Yes | R15 | Partial | IAM automation: tests in CI, -WhatIf before changes, review before push | IAM repositories |
| 8.26 Application security requirements | Yes | Baseline | Not in lab | Security requirements in software purchases |  |
| 8.27 Secure system architecture and engineering principles | Yes | R08 | Documented | Least privilege, identity first, IT/OT separation | [iam-platform-comparison](https://github.com/HassanNadeemCyberSec/iam-platform-comparison) |
| 8.28 Secure coding | Yes | R04 R15 | Partial | PowerShell code tested with Pester; secrets never in code; input validated | IAM repositories |
| 8.29 Security testing in development and acceptance | Yes | R15 | Implemented | Automated Pester tests on every push in GitHub Actions | IAM repositories |
| 8.30 Outsourced development | Yes | Baseline | Not in lab | Security requirements in development contracts |  |
| 8.31 Separation of development, test and production environments | Yes | R12 R15 | Implemented | Simulate mode with sample tenants; the production tenant is touched only with -TenantId | IAM repositories |
| 8.32 Change management | Yes | R06 R12 | Partial | Changes previewed with -WhatIf, confirmed, logged; Conditional Access deployed report-only first | IAM repositories |
| 8.33 Test information | Yes | R13 | Implemented | Only fictional identities in sample and test data | IAM repositories |
| 8.34 Protection of information systems during audit testing | Yes | R12 | Implemented | Audit scripts are read-only (GET only) and request read scopes only | [entra-id-access-review](https://github.com/HassanNadeemCyberSec/entra-id-access-review); [entra-id-nonhuman-identity-inventory](https://github.com/HassanNadeemCyberSec/entra-id-nonhuman-identity-inventory) |
