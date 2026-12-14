# Plan layout

Written in the owner's language. One block per action, numbered in execution order.

```markdown
# Plan <slug>

## Overview
- Machine(s): <...>
- Actions: <n> (approved <n>, rejected <n>)
- Restore point: <what, who makes it>
- Estimated time: <minutes>
- Reboot needed: <yes/no>

## Action 1: <title>
- Status: approved | modified | rejected | to decide
- Why: <finding # from the analysis>
- Risk: low | medium | high · <what could go wrong>
- Who runs it: Claude (agent machine) | owner
- Commands:
  ```
  <exact commands, one comment line each>
  ```
- Verify: <command and expected result>
- Roll back: <exact commands or restore point>
- Package checklist: <only for new software, the table from sources-and-packages.md filled in>
```

Rules:
- Commands are complete and copyable: no placeholders the owner must guess.
- One action changes one thing. Split bigger changes.
- Pin versions where the source allows it.
- Brainstorming plan: replace actions with "Option A/B/C" blocks (what, pros, cons, cost, risk) and a recommendation.
