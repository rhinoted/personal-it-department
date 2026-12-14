# 04-plan: findings to approved plan

Write the exact, reversible actions for the chosen findings and get the owner's approval for each. Skippable (see `policies/ticket-types.md`).

## Inputs

| Source | File/Location | Section/Scope | Why |
|--------|--------------|---------------|-----|
| Previous stage | `../03-analyse/output/<slug>-analysis.md` | findings marked "in plan" | what to fix |
| Previous stage | `../01-request/output/<slug>-ticket.md` | Full file | permission level, goal |
| Shared | `../../inventory/<machine>/sheet.md` | Full file | current setup |
| Shared | `../../policies/sources-and-packages.md` | Full file | rules for new software |
| Shared | `../../policies/backup.md` | "Restore point" | restore point per machine |
| Shared | `../../policies/permission-levels.md` | target machine's row, "Exceptions" | allowed actions and executor |
| Shared | `../../policies/ticket-lifecycle.md` | "Progress log" | progress log |
| Reference | `references/plan-template.md` | Full file | plan layout |

## Process

1. Order the actions: restore point first, then lowest risk to highest.
2. For each action write: why, risk, exact commands, who runs them, how to verify, how to roll back.
3. New software: fill the package checklist; check versions and release notes on official sources only.
4. Brainstorming tickets: write options with pros and cons instead of commands; the plan is the proposal and the ticket goes to 06.
5. Present the plan (checkpoint); mark each action `approved`, `modified` or `rejected`.
6. Run the audit, save, update "Stage:", commit.

## Checkpoints

| After Step | Agent Presents | Human Decides |
|------------|---------------|---------------|
| 4 | full plan, one action at a time, with risk and rollback | approve, edit or reject each action |

## Audit

| Check | Pass Condition |
|-------|---------------|
| Restore point | the first action creates or confirms one, as `backup.md` requires |
| Rollback | every action has a rollback or says why none is needed |
| Permissions | no action exceeds the machine's level; commands for machines other than the agent machine are run by the owner |
| Sources | every new package has a complete checklist; no forbidden pattern from `sources-and-packages.md` |
| Approval | every action is marked; nothing unmarked goes to 05 |

## Outputs

| Artifact | Location | Format |
|----------|----------|--------|
| Plan | `output/<slug>-plan.md` | layout from `references/plan-template.md` |
