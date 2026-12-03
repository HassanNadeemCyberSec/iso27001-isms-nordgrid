# 3. Risk assessment method

ISO/IEC 27001:2022 clauses 6.1.2 and 8.2

## 3.1 Steps

1. **List the assets** in scope with their owner and how much confidentiality, integrity and
   availability matter ([asset inventory](../register/asset-inventory.csv)).
2. **Find the risks:** for each important asset, what could go wrong (threat) and what weakness
   would let it happen (vulnerability).
3. **Rate each risk** with likelihood and impact, 1 to 5 each. Risk score = likelihood x impact.
4. **Decide the treatment** and pick controls from Annex A ([risk register](../register/risk-register.csv)).
5. **Rate the residual risk**: the risk left after the controls work.
6. **Owner accepts** the residual risk, or management does if it is still High or Critical.

The assessment is repeated every year and after major changes (new system, serious incident,
new law).

## 3.2 Likelihood

| Score | Name | Meaning |
|---|---|---|
| 1 | Rare | Less than once in 10 years; needs an unusual combination of events |
| 2 | Unlikely | Once in 5 to 10 years |
| 3 | Possible | Once in 1 to 5 years; has happened to similar companies |
| 4 | Likely | About once a year; common attack technique |
| 5 | Almost certain | Several times a year, or already seen at NordGrid |

## 3.3 Impact

| Score | Name | Money | Operations | Legal / reputation |
|---|---|---|---|---|
| 1 | Negligible | < 10,000 EUR | No noticeable effect | None |
| 2 | Minor | < 100,000 EUR | One team affected for hours | Internal only |
| 3 | Moderate | < 1 M EUR | One department down for a day | Report to an authority possible |
| 4 | Major | < 5 M EUR | Several departments down for days | Reportable incident, fine possible, local press |
| 5 | Severe | > 5 M EUR | Company-wide outage, or effect on grid operation | Licence or certificate at risk, national press |

## 3.4 Risk levels and acceptance

| Score | Level | What must happen |
|---|---|---|
| 1-4 | Low | Owner may accept |
| 5-9 | Medium | Owner may accept; review every year |
| 10-16 | High | Must be treated; residual High needs the CISO's written acceptance and a plan |
| 20-25 | Critical | Must be treated at once; only management may accept, for a limited time |

```
              Impact
           1    2    3    4    5
 L   5     5   10   15   20   25
 i   4     4    8   12   16   20
 k   3     3    6    9   12   15
 e   2     2    4    6    8   10
     1     1    2    3    4    5
```

## 3.5 Treatment options

| Option | Meaning | Example |
|---|---|---|
| Modify | Add or improve controls | Require MFA for admins |
| Avoid | Stop the activity | Disable legacy authentication completely |
| Share | Transfer part of the risk | Cyber insurance, managed SOC |
| Retain | Accept the risk as it is | Low risks inside the acceptance criteria |

## 3.6 Why this method

It is simple enough for a small team to repeat every year, it gives the same result when two people
use it, and the impact scale uses NordGrid's own thresholds. ISO 27001 does not prescribe a method,
only that it gives consistent, comparable results; ISO/IEC 27005 gives guidance. BSI standard 200-3
uses the same idea with a 4x4 matrix.
