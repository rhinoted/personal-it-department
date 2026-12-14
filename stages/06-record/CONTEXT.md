# 06-record: update the department memory and archive

Write what happened into the inventory, propose follow-ups, archive the ticket, commit.

## Inputs

| Source | File/Location | Section/Scope | Why |
|--------|--------------|---------------|-----|
| Previous stages | `../0[1-5]-*/output/<slug>-*.md` | whatever exists for this ticket | what happened |
| Shared | `../../inventory/<machine>/` | `sheet.md`, `diary.md`, `recipe.md` | files to update |
| Shared | `../../inventory/` | `installs-log.md`, `decisions-log.md`, `network.md`, `ideas.md` | logs to update |
| Shared | `../../policies/sensitive-data.md` | "Redaction rules" | redaction |
| Shared | `../../policies/ticket-lifecycle.md` | "Closing and alignment", "Archive" | closing and archive rules |
| Reference | `references/updating-inventory.md` | Full file | what goes where, entry formats |

## Process

1. Update `sheet.md` of each machine to the state after the ticket (date the "Last updated:" line; "Last audit" for audits).
2. Append a diary entry per machine; update `recipe.md` if the setup changed.
3. Append rows to `installs-log.md` and `decisions-log.md` when relevant; update `network.md` and `ideas.md` if needed.
4. Write the summary with outcome and proposed follow-up tickets.
5. Run the audit.
6. Move every file of the ticket from `../0[1-6]-*/output/` to `../../ticket-archive/<slug>/`.
7. Commit with message `<slug>: closed (<outcome>)`.
8. Project alignment (`../../policies/ticket-lifecycle.md`, "Closing and alignment"):
   - run `python3 ../../tools/check-consistency.py` and fix every problem it lists;
   - re-read the project texts that describe what the ticket changed (`README.md`, the `CONTEXT.md` files, `policies/`, `inventory/network.md`, `inventory/ideas.md`, other machines' sheets) and align them;
   - run `bash ../../tools/status.sh`: the closed ticket must be gone and the to-do lines must match the outcome;
   - commit `alignment after <slug>: <what changed>` (skip if nothing changed).
9. Only when the checker prints "no problems" and the tree is committed, tell the owner, as the last line of the reply: "Project state updated and aligned: you can /clear."

## Audit

| Check | Pass Condition |
|-------|---------------|
| Inventory matches outcome | every executed action is reflected in the machine's sheet |
| Discoveries | every item in the analysis "Changes against the sheet" and every new fact in data/outcome that matters for future work is in the sheet or diary |
| Logs | every install or removal has a row with source and undo; every decision has a row |
| Redaction | no sensitive data in any updated file |
| Archive | no file of this ticket remains in any stage `output/` |
| Alignment | `check-consistency.py` prints "no problems", `status.sh` matches the outcome, `git status` is clean, the owner was told they can `/clear` |

## Outputs

| Artifact | Location | Format |
|----------|----------|--------|
| Summary | `../../ticket-archive/<slug>/<slug>-summary.md` | outcome, changes, open items, follow-up tickets |
| Archived ticket | `../../ticket-archive/<slug>/` | all files of the ticket |
| Inventory updates | `../../inventory/` | updated sheets, diaries, recipes, logs |
