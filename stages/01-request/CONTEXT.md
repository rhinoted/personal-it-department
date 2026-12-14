# 01-request: request to ticket

Turn the owner's request into a ticket with machine, type, goal, done criteria and permission level.

## Inputs

| Source | File/Location | Section/Scope | Why |
|--------|--------------|---------------|-----|
| Owner | conversation | the request | what to do |
| Shared | `../../inventory/network.md` | "Machines" | machine list and roles |
| Shared | `../../policies/ticket-types.md` | Full file | ticket types, stages skipped, extra references |
| Shared | `../../policies/permission-levels.md` | "Levels", target machine's row | who may run what |
| Shared | `../../policies/ticket-lifecycle.md` | "Ticket name", "Progress log", "Conflicts" | naming, progress log, open-ticket check |
| Reference | `references/ticket-template.md` | Full file | ticket file layout |
| Open tickets | `../0*/output/*-ticket.md` | "Stage:" line only | conflict check |

## Process

1. Read the request. If it is only a question about a machine, answer from `../../inventory/` and stop (no ticket).
2. Look for open tickets on the same machine; if any, tell the owner and ask whether to go on.
3. Identify machine(s) and ticket type. Build the slug.
4. Ask only the facts that are missing (symptoms for debug, program name for installs, desired outcome).
5. Write goal, done criteria, permission level, planned and skipped stages, extra references for this type.
6. Present the ticket summary (checkpoint).
7. Save `output/<slug>-ticket.md` with "Stage: 01 completed" and the first Progress line; commit.

## Checkpoints

| After Step | Agent Presents | Human Decides |
|------------|---------------|---------------|
| 5 | slug, machine, type, goal, done criteria, stages to run and skip | confirm, change scope, or drop |

## Audit

| Check | Pass Condition |
|-------|---------------|
| Single goal | the ticket states one goal and measurable done criteria |
| Permission level | taken from `permission-levels.md` for every machine involved |
| Stages | planned and skipped stages match `ticket-types.md` or the difference is explained |

## Outputs

| Artifact | Location | Format |
|----------|----------|--------|
| Ticket | `output/<slug>-ticket.md` | layout from `references/ticket-template.md` |
