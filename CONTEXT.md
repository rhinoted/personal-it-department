# Personal IT Department

Ticket pipeline for every IT job on the owner's machines, backed by a living inventory and fixed policies.

## Task Routing

| Task Type | Go To | Description |
|-----------|-------|-------------|
| New request | `stages/01-request/CONTEXT.md` | Turn a request into a ticket with machine, type, goal, permission level |
| Data collection | `stages/02-collect/CONTEXT.md` | Read-only commands and scripts, redacted results |
| Analysis | `stages/03-analyse/CONTEXT.md` | Diff with known state, findings by severity, source checks |
| Plan | `stages/04-plan/CONTEXT.md` | Actions with restore point, commands, verification, rollback; owner approves |
| Execution | `stages/05-execute/CONTEXT.md` | Step by step, logged before and after each step |
| Close | `stages/06-record/CONTEXT.md` | Update inventory, archive ticket, commit |
| Machine question | `inventory/CONTEXT.md` | Answer from the inventory without opening a ticket |

## Shared Resources

| Resource | Location | Contains |
|----------|----------|----------|
| Inventory | `inventory/CONTEXT.md` | Machine sheets, diaries, rebuild recipes, network, logs, ideas |
| Policies | `policies/CONTEXT.md` | Sources, permissions, sensitive data, backup, ticket types, ticket lifecycle |
| Tools | `tools/CONTEXT.md` | Audit scripts (Linux user, Linux root, Windows), quick drift check, status and consistency scripts, report format, router checklist |
| Closed tickets | `ticket-archive/` | One folder per closed ticket; for the owner's history, not for agents |
