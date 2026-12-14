# 02-collect: gather facts, read only

Collect the facts the ticket needs, with read-only commands, and save them redacted.

## Inputs

| Source | File/Location | Section/Scope | Why |
|--------|--------------|---------------|-----|
| Previous stage | `../01-request/output/<slug>-ticket.md` | Full file | scope and permission level |
| Shared | `../../inventory/<machine>/sheet.md` | Full file | known state, what to verify |
| Shared | `../../tools/report-format.md` | Full file | report shape |
| Shared | `../../tools/` | the one script for this machine type | read-only commands |
| Shared | `../../policies/sensitive-data.md` | "Redaction rules" | redaction |
| Shared | `../../policies/permission-levels.md` | target machine's row, "Data transport" | who runs what |
| Shared | `../../policies/ticket-lifecycle.md` | "Progress log", "Knowledge always current" | progress log, drift check |
| Reference | `references/how-to-collect.md` | Full file | how to hand commands to the owner and receive output |

## Process

1. Drift check: on every Linux machine involved, start with `tools/quick-check.sh <machine> <sheet date>` (or its key commands) and compare with `sheet.md`; write important differences into the inventory at once and tell the owner if they change the ticket's premises.
2. Decide which facts are needed for the goal; prefer the standard script, add targeted commands only if needed.
3. Agent machine: run the commands directly. Other machines: give the owner the commands as described in `references/how-to-collect.md`.
4. Every time output arrives (pasted or run), redact it and append it at once to `output/<slug>-data.md` ("Status: partial"); log the step in the ticket.
5. Check each report is complete (`=== END OF REPORT ===` present) and from the right machine.
6. When all facts are in, set "Status: complete", run the audit, update "Stage:", commit.

## Audit

| Check | Pass Condition |
|-------|---------------|
| Read only | no command in this stage changed anything on any machine |
| Drift check | the sheet was compared with the machine's current state and the result logged |
| Redaction | no secret, serial, MAC, Wi-Fi name, public IP or personal file name in the file |
| Completeness | every report has its header and end marker; every fact the goal needs is present |

## Outputs

| Artifact | Location | Format |
|----------|----------|--------|
| Collected data | `output/<slug>-data.md` | header (ticket, Status, list of reports), then each report verbatim after redaction |
