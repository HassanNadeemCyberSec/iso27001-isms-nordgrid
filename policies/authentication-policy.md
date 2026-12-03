# Authentication policy

| | |
|---|---|
| Owner | CISO; operated by the IAM team |
| Version | 1.0, December 2026 |
| ISO/IEC 27001:2022 Annex A | 5.17, 8.5, 5.29 |

## 1. People

| # | Rule | How |
|---|---|---|
| AU-1 | Every user signs in with multi-factor authentication | Conditional Access CA002 |
| AU-2 | Administrators use phishing-resistant MFA (FIDO2 key or Windows Hello for Business) | Conditional Access CA001 with authentication strength |
| AU-3 | Legacy authentication (POP, IMAP, SMTP basic auth) is blocked | Conditional Access CA003 |
| AU-4 | Sign-ins from outside Germany are blocked unless an exception is approved | Conditional Access CA004 |
| AU-5 | Admin sessions expire after 4 hours | Conditional Access CA006 |
| AU-6 | Passwords: at least 14 characters, checked against banned lists; no forced regular changes unless compromise is suspected | Entra ID password protection |
| AU-7 | New accounts get a one-time password that must be changed at first sign-in, or a Temporary Access Pass | JML automation |
| AU-8 | MFA methods are registered within 14 days of the start date; accounts without MFA are reviewed | Access review rule AR-010 |

The Conditional Access policies are kept as code with a business reason for each one:
[Conditional Access framework](https://github.com/HassanNadeemCyberSec/entra-id-conditional-access-framework).
They are first deployed in report-only mode.

## 2. Emergency access (break-glass)

- Two cloud-only emergency accounts with Global Administrator, excluded from all Conditional Access
  policies, protected with FIDO2 keys kept in a safe.
- Every sign-in to them raises an alert to the SOC.
- Tested every 6 months.

## 3. Applications and scripts

| # | Rule |
|---|---|
| AU-9 | Prefer managed identities; otherwise certificates; client secrets only with an approved reason |
| AU-10 | Client secrets are valid for at most 6 months, certificates for at most 12 months; both are rotated before expiry |
| AU-11 | Secrets are never stored in code or Git; scripts read them from a vault or environment variable |
| AU-12 | Expired credentials are deleted |

Checked by the [non-human identity inventory](https://github.com/HassanNadeemCyberSec/entra-id-nonhuman-identity-inventory).
