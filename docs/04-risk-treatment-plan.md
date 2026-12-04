# 4. Risk treatment plan

ISO/IEC 27001:2022 clauses 6.1.3 and 8.3

The full register is in [risk-register.md](risk-register.md) (source:
[register/risk-register.csv](../register/risk-register.csv)). This plan lists the open actions, who
owns them and when they are due.

## 4.1 Result of the assessment (December 2026)

| Level | Before treatment | After treatment |
|---|---|---|
| Critical | 1 | 0 |
| High | 12 | 3 |
| Medium | 2 | 9 |
| Low | 0 | 3 |

The biggest reductions come from the identity controls already built in the lab: JML automation
(R02, R03), the first access review (R01, R03, R09) and the IT/OT identity separation (R08).

## 4.2 Residual risks that stay High

The three remaining High risks need the CISO's written acceptance with a plan (see
[03 Risk method](03-risk-method.md)):

| Risk | Residual | Why it is still High | Plan |
|---|---|---|---|
| R01 Admin account phished | 2 x 5 = 10 | Impact stays Severe: a Global Administrator controls everything | Phishing-resistant MFA for all admins; Privileged Identity Management (just-in-time admin) needs P2 |
| R04 Application secret leaks | 2 x 5 = 10 | Some apps still use client secrets | Move to certificates or managed identities by 2027-03-31 |
| R07 Ransomware | 2 x 5 = 10 | Outside the identity scope of the lab | EDR, patching and tested offline backups (Head of IT) |

## 4.3 Open actions

| # | Action | Risks | Owner | Due | Status |
|---|---|---|---|---|---|
| T1 | Revoke tenant-wide admin consent for Microsoft Graph Command Line Tools; grant only to named admins | R11 | IAM team | 2026-12-15 | **Done 2026-12-04**: all 10 admin-consented permissions revoked |
| T2 | Create a second break-glass account with a FIDO2 key; test both | R06 | CISO | 2026-12-31 | **Done 2026-12-04**, with a deviation: no FIDO2 key available, so Microsoft Authenticator is used; both accounts tested |
| T3 | Buy Entra ID P1 and deploy CA001 to CA004 in report-only, then On | R01 R05 R14 | CISO | 2027-01-31 | Waiting for budget |
| T4 | Export Entra ID sign-in and audit logs to the SIEM (free tier keeps 7 days) | R10 | SOC | 2027-01-31 | Planned |
| T5 | Users without MFA: register within 14 days or disable | R01 R14 | IAM team | 2026-12-31 | **Done 2026-12-04**: 5 users registered Microsoft Authenticator |
| T6 | Replace client secrets with certificates or managed identities | R04 | IAM team | 2027-03-31 | Planned; interim step done 2026-12-04: all secrets rotated to 6 months |
| T7 | Give Megan Bowen her Sales groups (access drift found in review) | R03 | IAM team | 2026-12-10 | Open |
| T8 | Configuration export of Entra ID settings to Git | R12 | IAM team | 2027-03-31 | Planned |

Actions T1, T2, T5 and T7 come from real findings in the NordGrid lab tenant; see the
[internal audit](../audits/internal-audit-2026-12.md). The effect of T1, T2 and T5 was measured by the
automated control check; see [05 Objectives, section 5.4](05-objectives-and-metrics.md).

## 4.4 Approval

| Role | Decision | Date |
|---|---|---|
| CISO | Accepts residual High risks R01, R04, R07 with the plans above, until 2027-06-30 | 2026-12-03 |
| Managing director | Approves the risk treatment plan and the P1 licence budget (T3) | 2026-12-03 |

*Fictional approvals for the portfolio company.*
