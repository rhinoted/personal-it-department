# Updating the inventory

## What goes where

| Event | File |
|-------|------|
| state of the machine changed (software, config, security, backup date) | `<machine>/sheet.md` |
| anything happened (audit, fix, install, problem found) | `<machine>/diary.md` |
| the way to rebuild the machine changed | `<machine>/recipe.md` |
| install, removal, major update | `installs-log.md` |
| choice between alternatives, policy change | `decisions-log.md` |
| new connection, exposure or host relation | `network.md` |
| idea postponed | `ideas.md` |

## Formats (in the owner's language)

Diary entry:
```markdown
### YYYY-MM-DD · <slug> · <title>
<2-5 lines: what was done or found, outcome, what is still open>
```

Install log row:
```
| YYYY-MM-DD | laptop | removed | someapp | 1.2.3 | snap | someone (unverified) | private publisher, abandoned since 2019 | `sudo snap install someapp` (not advised) | <slug> |
```

Summary file:
```markdown
# Summary <slug>

Outcome: completed | partial | cancelled
Closed: YYYY-MM-DD

## What was done
## What changed in the inventory
## Still open
## Suggested tickets
- <type> <machine>: <one line>
```

## Rules

- The sheet describes the present; history goes to the diary. Do not pile history into the sheet.
- Remove items from the sheet's "Open" section once solved; add new ones found.
- Keep sheets under 200 lines: move detail to the diary if they grow.
