# 2. Leadership and roles

ISO/IEC 27001:2022 clauses 5.1 to 5.3; Annex A 5.2, 5.4, 5.5

## 2.1 Management commitment (5.1)

The managing director (Geschäftsführung) of NordGrid:

- approves the [information security policy](../policies/information-security-policy.md) and the
  risk acceptance criteria;
- provides budget and people for the ISMS (for example licences for Conditional Access);
- accepts residual risks above the threshold, in writing;
- chairs the [management review](06-management-review-2026-12.md) at least once a year.

Under NIS2, management must approve the cybersecurity risk-management measures, oversee them, and
take part in training. Management can be held liable when they do not.

## 2.2 Roles

| Role | Who (fictional) | Responsibilities |
|---|---|---|
| Managing director | Geschäftsführung | Owns the ISMS, approves policies, accepts risks, management review |
| CISO / Information Security Officer (ISB) | CISO | Runs the ISMS, risk assessment, reports to management, contact for BNetzA and BSI |
| ISMS manager | GRC team | Documents, SoA, internal audit plan, metrics, corrective actions |
| IAM team | IT | JML automation, access reviews, privileged access, application identities |
| SOC | IT Security | Monitoring, incident detection and response, reporting to BSI within deadlines |
| Asset owners | Department heads | Classify their information, approve and review access to their systems |
| Data protection officer | DPO | GDPR, personal data breaches |
| All staff | Everyone | Follow policies, report incidents and suspicious events |

## 2.3 RACI for the main ISMS activities

R = does the work, A = accountable, C = consulted, I = informed

| Activity | Management | CISO | ISMS manager | IAM team | SOC | Asset owners |
|---|---|---|---|---|---|---|
| Information security policy | A | R | C | I | I | I |
| Risk assessment | I | A | R | C | C | C |
| Risk acceptance | A | R | C | I | I | C |
| Statement of Applicability | I | A | R | C | C | I |
| Joiner-mover-leaver | I | I | I | R/A | I | C |
| Access review | I | A | C | R | I | R |
| Privileged access (admin roles) | I | A | I | R | C | I |
| Incident response | I | A | I | C | R | C |
| Internal audit | I | A | R | C | C | C |
| Management review | A | R | R | I | I | I |

**Segregation of duties:** the ISMS manager who runs the internal audit does not audit the IAM
processes they operate. Access reviewers do not review their own access.

## 2.4 Contacts with authorities and groups (Annex A 5.5, 5.6)

| Contact | When |
|---|---|
| BSI (reporting office) | Significant incidents under NIS2: early warning within 24 hours, report within 72 hours, final report within one month |
| Federal Network Agency (BNetzA) | ISMS certificate under the IT security catalogue |
| Data protection authority (Berlin) | Personal data breaches within 72 hours (GDPR Art. 33) |
| Police (LKA Berlin cybercrime unit) | Criminal attacks, extortion |
| UP KRITIS, Allianz für Cyber-Sicherheit | Information sharing with other operators (planned) |
