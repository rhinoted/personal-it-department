# 03-analyse: facts to findings

Compare the collected facts with the known state and the policies, and list findings by severity.

## Inputs

| Source | File/Location | Section/Scope | Why |
|--------|--------------|---------------|-----|
| Previous stage | `../01-request/output/<slug>-ticket.md` | Full file | goal and done criteria |
| Previous stage | `../02-collect/output/<slug>-data.md` | Full file | facts |
| Shared | `../../inventory/<machine>/sheet.md` | Full file | previous state, for the diff |
| Shared | `../../inventory/<machine>/diary.md` | last 5 entries (full file for debug) | known problems |
| Shared | `../../policies/sources-and-packages.md` | "Allowed sources", "Package checklist" | source and publisher checks |
| Shared | `../../tools/router-checklist.md` | Full file, router tickets only | router checks |
| Shared | `../../policies/ticket-lifecycle.md` | "Progress log" | progress log |
| Reference | `references/severity-scale.md` | Full file | severity scale and analysis layout |

## Process

1. Diff facts against the machine sheet: what is new, changed, gone.
2. Turn every relevant difference or policy breach into a finding with evidence (quote the line from the data) and severity.
3. For every package of interest, name source and publisher; flag anything outside the allowed sources.
4. Debug tickets: list hypotheses, most likely first, each with the read-only check that would confirm it.
5. When facts are missing, go back to 02 rather than guess. For product facts, use official documentation only.
6. Present findings (checkpoint); record which ones the owner wants to act on.
7. Run the audit, save, update "Stage:", commit.

## Checkpoints

| After Step | Agent Presents | Human Decides |
|------------|---------------|---------------|
| 5 | findings sorted by severity, each with a one-line suggested action | which findings go to the plan, which are accepted as they are |

## Audit

| Check | Pass Condition |
|-------|---------------|
| Evidence | every finding cites the data it comes from |
| Severity | every finding has one level from `severity-scale.md` |
| Sources | every package claim names source and publisher |
| No action yet | nothing was changed on any machine |

## Outputs

| Artifact | Location | Format |
|----------|----------|--------|
| Analysis | `output/<slug>-analysis.md` | layout from `references/severity-scale.md`, with the owner's choices marked |
