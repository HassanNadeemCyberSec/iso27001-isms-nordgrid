# Information security policy

| | |
|---|---|
| Owner | CISO |
| Approved by | Managing director, NordGrid GmbH |
| Version | 1.0, December 2026 |
| Review | Every year, and after major changes |
| ISO/IEC 27001:2022 | Clause 5.2; Annex A 5.1, 5.10, 5.12 |

## 1. Why this policy exists

NordGrid operates part of the power grid. People and businesses depend on it, and the law requires
us to protect the systems and information that support it. This policy sets the direction; the topic
policies below give the rules.

## 2. Objectives

1. **Protect** the confidentiality, integrity and availability of NordGrid's information.
2. **Meet our obligations** under the IT security catalogue (EnWG § 11), NIS2 and GDPR.
3. **Give the right people the right access for the right time**, and be able to prove it.
4. **Detect and respond** to incidents quickly and report them on time.
5. **Improve continually**, based on risks, audits and incidents.

Measurable objectives are in [05 Objectives and metrics](../docs/05-objectives-and-metrics.md).

## 3. Commitments

Management commits to meet applicable requirements, to provide the resources the ISMS needs, and
to continually improve it.

## 4. Principles

- **Risk-based:** controls are chosen from the [risk register](../register/risk-register.csv).
- **Least privilege:** access only for what the job needs, removed when no longer needed.
- **Identity first:** every person and application has one accountable identity, protected by
  strong authentication.
- **Security by default:** new systems start with secure settings; changes are tested first.
- **Evidence:** important decisions and changes are logged and kept.

## 5. Information classification (Annex A 5.12)

| Class | Examples | Rule |
|---|---|---|
| Public | Press releases, grid outage map | Can be shared freely |
| Internal | Intranet, internal procedures | Staff and contracted suppliers only |
| Confidential | HR data, contracts, network plans, audit reports | Need-to-know; encrypted when sent outside |
| Strictly confidential | Grid control access data, admin credentials, incident details | Named people only; never sent by plain email |

## 6. Acceptable use (Annex A 5.10)

Staff use NordGrid systems for work, do not share accounts or MFA, do not install unapproved
software, and report anything suspicious to the SOC at once.

## 7. Topic policies

| Policy | Covers |
|---|---|
| [Access control policy](access-control-policy.md) | Who gets access, JML, reviews, privileged and application access |
| [Authentication policy](authentication-policy.md) | MFA, passwords, emergency access, application credentials |
| [Logging and monitoring policy](logging-and-monitoring-policy.md) | What is logged, how long, who watches |

## 8. Breaches of this policy

Breaches are handled through the HR disciplinary process (Annex A 6.4). Exceptions need a written,
time-limited approval from the CISO.
