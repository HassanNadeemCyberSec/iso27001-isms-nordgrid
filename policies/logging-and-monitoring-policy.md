# Logging and monitoring policy

| | |
|---|---|
| Owner | CISO; operated by the SOC |
| Version | 1.0, December 2026 |
| ISO/IEC 27001:2022 Annex A | 8.15, 8.16, 8.17, 5.28, 5.33 |

## 1. What is logged

| Source | Events | Kept for |
|---|---|---|
| Entra ID sign-in logs | All interactive and non-interactive sign-ins, service principal sign-ins | 1 year in the SIEM |
| Entra ID audit logs | User, group, role, application and policy changes | 1 year in the SIEM |
| IAM automation logs | Every JML action and access review decision, with result | 3 years (audit evidence) |
| Access review evidence | Snapshots, decisions, remediation log, evidence report | 3 years |
| Active Directory | Logons, account and group changes on domain controllers | 1 year in the SIEM |

Entra ID keeps logs for only 7 days on the free tier and 30 days with P1/P2, so logs are exported to
the SIEM. Logs are read-only for everyone except the SOC platform team, and clocks are synchronised
with a trusted time source.

## 2. What is monitored

The SOC raises an alert for:

- any sign-in to an emergency (break-glass) account;
- a new Global Administrator or other privileged role assignment;
- a new application credential or admin consent for an application;
- Conditional Access policy changes or deletions;
- sign-ins from a blocked country, impossible travel, or many failed MFA attempts;
- disabled accounts that sign in successfully.

## 3. Response

Alerts are triaged within 1 hour during working hours. A compromised account is handled like a
leaver: disable, revoke sessions, reset credentials, then investigate.
