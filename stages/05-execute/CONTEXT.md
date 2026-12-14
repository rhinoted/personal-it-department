# 05-execute: apply the plan

Carry out the approved actions one step at a time, logging before and after each step. Skippable (see `policies/ticket-types.md`).

## Inputs

| Source | File/Location | Section/Scope | Why |
|--------|--------------|---------------|-----|
| Previous stage | `../04-plan/output/<slug>-plan.md` | actions marked `approved` or `modified` | what to run |
| Previous stage | `../01-request/output/<slug>-ticket.md` | "Stage:", "Progress" | where execution stands |
| Shared | `../../policies/permission-levels.md` | target machine's row | executor mode |
| Shared | `../../policies/ticket-lifecycle.md` | "Progress log", "Resume" | logging and resume rules |
| Reference | `references/execution-protocol.md` | Full file | step protocol, stop rules |

## Process

1. Check no other ticket is executing on the same machine.
2. Confirm the restore point exists (ask the owner to confirm for machines other than the agent machine). No restore point, no execution.
3. For each approved action, follow `references/execution-protocol.md`: log "running", run or hand over the step, check the result, log the outcome.
4. Stop at the first unexpected result: log it, explain it, propose rollback or a plan change. Never improvise a fix outside the plan.
5. After the last action, run the verifications from the plan.
6. Write the outcome file, update "Stage:", commit.

## Audit

| Check | Pass Condition |
|-------|---------------|
| Only approved actions | every executed step belongs to an approved action |
| Log complete | every step has a "running" line and an outcome line in the ticket |
| Verification | every action's verification was run and its result recorded |
| Deviations | every deviation from the plan is written in the outcome with its reason |

## Outputs

| Artifact | Location | Format |
|----------|----------|--------|
| Outcome | `output/<slug>-outcome.md` | per action: done/failed/skipped, key output lines (redacted), verification result, deviations |
