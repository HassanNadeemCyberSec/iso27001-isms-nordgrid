# Internal audit report: identity and access controls

ISO/IEC 27001:2022 clauses 9.2 and 10.2

| | |
|---|---|
| Audit | IA-2026-01 |
| Date | 3 December 2026 |
| Scope | Identity and access controls in the NordGrid Entra ID tenant: Annex A 5.15, 5.16, 5.17, 5.18, 5.23, 5.29, 6.5, 8.2, 8.5, 8.15 |
| Criteria | ISO/IEC 27001:2022, [access control policy](../policies/access-control-policy.md), [authentication policy](../policies/authentication-policy.md), [logging and monitoring policy](../policies/logging-and-monitoring-policy.md) |
| Auditor | ISMS manager (does not operate the IAM processes) |
| Auditees | IAM team, CISO |
| Method | Interviews, document review, and technical checks in the tenant (read-only) |

## 1. Summary

| Result | Count |
|---|---|
| Conforming | 5 |
| Minor nonconformity | 3 |
| Observation | 3 |
| Major nonconformity | 0 |

The identity lifecycle and the access review work as designed and leave good evidence. The gaps are
in authentication (MFA not enforced everywhere), application consent, and emergency access.

## 2. Results per control

| Control | Checked | Evidence | Result |
|---|---|---|---|
| 5.16 Identity management | Joiners, movers and leavers in the HR file match the tenant | JML audit logs from 2026-11-30, Entra ID audit logs | Conforming |
| 6.5 After termination | Leaver Lee Gu disabled, sessions revoked, groups removed | JML log, user object | Conforming |
| 5.18 Access rights | A full campaign with decisions, guards and evidence | Campaign AR-2026-12-03: 24 items, 5 reviewers, all decided, 3 changes done | Conforming |
| 8.2 Privileged access | Number of Global Administrators, admin accounts separate | Role assignments after the review | Conforming (see OBS-1) |
| 5.15 Access control | Access through role groups only | Group memberships vs `access_mapping.json` | Conforming (see OBS-2) |
| 8.5 Secure authentication | MFA required for all users and admins | Authentication methods report; Conditional Access | **NC-1** |
| 5.17 / 5.23 Authentication information, cloud services | Application consents and credentials | Non-human identity inventory 2026-12-03 | **NC-2** |
| 5.29 Security during disruption | Emergency access accounts | Break-glass account and exclusion group | **NC-3** |
| 8.15 Logging | Log availability and retention | Entra ID log settings | Observation OBS-3 |

## 3. Findings

### NC-1 Minor: MFA is not enforced for all users (8.5, policy AU-1)

**Requirement:** every user signs in with MFA.
**Found:** 5 enabled users have no MFA method registered. The Conditional Access policies that
would enforce MFA (CA001, CA002) are written and tested offline but not deployed, because they need
an Entra ID P1 licence.
**Risk:** R01, R14.
**Correction:** register MFA for the 5 users or disable them (T5).
**Corrective action:** deploy the Conditional Access policies once licensed (T3). Until then, keep
the tenant's default MFA protection switched on and check it every month (metric O1).

### NC-2 Minor: tenant-wide admin consent for a powerful application (5.17, 5.23, policy AC-14)

**Requirement:** only the permissions an application needs; admin consent reviewed.
**Found:** Microsoft Graph Command Line Tools has admin consent **for all users** with
User.ReadWrite.All and other broad permissions. It was granted during first-time setup and never
reviewed.
**Risk:** R11. Any user signing in to this tool gets these delegated permissions, limited only by
their own rights.
**Correction:** revoke the tenant-wide consent; grant to named administrators only (T1).
**Corrective action:** restrict user consent, require the admin consent workflow, and include
consent grants in the monthly inventory.

### NC-3 Minor: only one emergency access account (5.29, authentication policy section 2)

**Requirement:** two break-glass accounts, tested every 6 months.
**Found:** one account (Emergency Access 01); no test record.
**Risk:** R06.
**Correction:** create the second account and test both (T2).

### Observations

| # | Observation | Suggestion |
|---|---|---|
| OBS-1 | Only one permanent Global Administrator besides the break-glass account. Meets the policy, but the company depends on one admin account | Consider a second named admin with phishing-resistant MFA, or just-in-time admin with PIM |
| OBS-2 | Megan Bowen has no Sales groups after Finance access was removed in the review (HR says Sales) | Re-run JML to restore her Sales access (T7); run JML right after each review |
| OBS-3 | Sign-in and audit logs are kept for 7 days on the free tier | Export to the SIEM (T4); the logging policy requires 1 year |

## 4. Follow-up

| Finding | Action | Owner | Due | Verified |
|---|---|---|---|---|
| NC-1 | T5, then T3 | IAM team, CISO | 2026-12-31 / 2027-01-31 | Correction done 2026-12-04 (T5: 8 of 9 accounts with MFA); stays open until enforcement (T3) and the tenant owner account are resolved |
| NC-2 | T1 | IAM team | 2026-12-15 | **Closed 2026-12-04**: no admin-consented permissions left for Graph Command Line Tools |
| NC-3 | T2 | CISO | 2026-12-31 | **Closed 2026-12-04**: two break-glass accounts, both tested (O8 = 2 of 2) |

Verification on 2026-12-04 used the automated control check
([05 Objectives, section 5.4](../docs/05-objectives-and-metrics.md)). Corrective actions are checked in the next internal audit (planned June 2027) and reported in the
[management review](../docs/06-management-review-2026-12.md).

*The checks were run in the real NordGrid lab tenant; the company and its people are fictional.*
