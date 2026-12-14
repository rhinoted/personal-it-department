# Ticket file layout

The ticket file is written in the owner's language and is the ticket's logbook. Every later stage
updates its "Stage:" line and appends to "Progress". Keep the markers `Stage:`, `Waiting on:` and
`· next:` in English: `tools/status.sh` reads them.

```markdown
# Ticket <slug>

Stage: 01 completed
Waiting on: <owner | department>
Opened: YYYY-MM-DD

## Request
<the owner's words, short>

## Ticket data
- Type: <audit | install | update | debug | backup | clone | router | lab | brainstorming>
- Machines: <machine, ...>
- Permission level: <from policies/permission-levels.md, per machine>
- Goal: <one sentence>
- Done when: <measurable done criteria>
- Planned stages: 01, 02, 03, 04, 05, 06
- Skipped stages: <with reason>
- Extra references: <from ticket-types.md>

## Notes
<facts the owner gave: symptoms, constraints, deadlines>

## Progress
- YYYY-MM-DD HH:MM · stage 01 · ticket opened · next: <next step>
```

Rules:
- Slug and progress format: `policies/ticket-lifecycle.md`.
- No sensitive data (`policies/sensitive-data.md`): describe, do not paste secrets or personal file names.
