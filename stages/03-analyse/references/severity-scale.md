# Severity scale and analysis layout

## Severity

| Level | Meaning | Examples |
|-------|---------|----------|
| `critical` | exposure or data at risk now | service open to the internet with weak auth, unencrypted disk on a laptop with personal data, malware signs |
| `important` | real risk that needs a plan soon | software from an unverified publisher, no backup outside the machine, security updates pending for weeks |
| `minor` | hardening or tidiness | unused service running, old snap revisions, cosmetic misconfiguration |
| `ok` | checked and fine | worth recording so the next audit knows it was verified |
| `unclear` | not enough data | needs a targeted collection step |

## Analysis layout (written in the owner's language)

```markdown
# Analysis <slug>

## Summary
<three lines: overall state, the most important finding, what is recommended>

## Changes against the sheet
- <new / changed / gone, with dates if known>

## Findings
| # | Severity | Finding | Evidence | Suggested action | Owner's choice |
|---|---|---|---|---|---|

## Hypotheses (debug only)
1. <hypothesis> · check: <read-only check>

## Checked and fine
- <items at level ok>
```

"Owner's choice" is one of: `in plan`, `accepted as is`, `to review`.
