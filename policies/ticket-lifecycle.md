# Ticket lifecycle

How a ticket lives from opening to archive, and how to resume it after an interruption.

## Ticket name

`YYYY-MM-DD-<type>-<machine>[-<topic>]`, all lowercase with hyphens. Examples:
`2026-01-15-audit-example-laptop`, `2026-01-20-install-example-laptop-lynis`.
Every file of the ticket is named `<slug>-<artifact>.md` (ticket, data, analysis, plan, outcome, summary); extra files go in a `<slug>-files/` folder.

## Progress log

The `<slug>-ticket.md` file is the ticket's logbook. It ends with a **Progress** section.

- Update it **after every significant step**, not only at the end of a stage: one line per step, with date and time.
  Format: `- YYYY-MM-DD HH:MM · stage NN · <what happened> · next: <what is left>`
- A report pasted by the owner is saved **at once** in `<slug>-data.md`, with "Status: partial" in the header until collection is finished.
- During execution, every step is written **before** as `running` and **after** with its outcome (`done`, `failed`, `skipped`).
- The "Stage:" line at the top of the ticket changes at every change of stage.
- The "Waiting on:" line right below says who must take the next step: `owner` or `department`. It is updated with the progress log.
- **End of stage:** the stage's artifact is written, the log updated, and a commit made:
  `<slug>: stage NN <name> completed` (see the project's Git rule).

## Knowledge always current

The inventory is the department's memory: a new conversation knows about the machines only what is written there.

**Write at once.** When an important fact about a machine emerges, Claude writes it in the sheet (current state) or diary (what happened) **at that moment**, without waiting for stage 06, in or out of a ticket, and commits `inventory <machine>: <what>`.
Important means: it changes how to work on that machine or how to recover it. For example:
- OS, kernel, firmware versions; programs installed or removed (also by the owner outside tickets);
- security configuration, exposed services, network;
- where backups and copies are, how old, how to restore them;
- paths, mount points, disks, VM names;
- oddities found while working (a command that does not behave as expected, an unusual path).
Not written: full command outputs (they live in the ticket files), details that will not matter again, sensitive data.

**Verify before working.** At the start of stage 02 of every ticket, on every Linux machine involved, run `tools/quick-check.sh <machine> <sheet date>`, or its most useful commands. Claude compares the result with the sheet: system, kernel, programs installed or removed, big updates, listening services, disks, VMs.
- No important difference: log "expected state confirmed" in the progress log.
- Differences: update sheet and diary at once; in stage 03 they become "Changes against the sheet". If the ticket's premises change, tell the owner before going on.
- Windows: the system and programs sections of `audit-windows.ps1`. Router: compare with the last checklist.

## Resume

Command `resume <slug>`, also in a new conversation:

1. Read `<slug>-ticket.md` ("Stage:" and the last Progress lines).
2. Read only the ticket files the current stage needs (as that stage's CONTEXT.md says).
3. If the last step is `running` without an outcome: **do not repeat it**. First check with a read-only command whether it took effect, log the result, then decide with the owner.
4. Summarise for the owner in three lines: where we were, what is done, next step.

## Status command

`status` runs `bash tools/status.sh` (read-only) and shows its output:

```
Open tickets
  2026-01-20-install-example-laptop-lynis · stage: 04 in progress
    next: owner approves the actions
To do per machine
  example-laptop
    - <every item of the sheet's "Open" section>
    (backup) Last backup: ...
```

The script reads the `*-ticket.md` files in the stages' `output/` folders ("Stage:" and the last "next:" of the log) and, per machine, the "## Open" section and the "- Last backup" line of `inventory/<machine>/sheet.md`. The same list opens by itself at every new conversation and after `/clear` (SessionStart hook in `.claude/settings.json`).

To keep the list right: stage 06 keeps each sheet's "Open" section current (remove solved items, add new ones).

## Conflicts

When opening a ticket, if the same machine already has an open ticket, tell the owner and ask
whether to go on. During execution, one ticket at a time per machine.

## Closing and alignment

At the end of every ticket, and at the end of any out-of-ticket work that changed project files:

1. **Project state current:** sheets, diaries, logs and "Open" sections reflect what happened; `bash tools/status.sh` shows the right tickets and to-dos.
2. **Links and references consistent:** `python3 tools/check-consistency.py` must print "no problems" (links, quoted paths, ticket names, archive, open tickets, sheet dates). Claude also re-reads the texts about what changed (`README.md`, the `CONTEXT.md` files, `policies/`, `network.md`, `ideas.md`) and aligns them.
3. **Commit** everything.
4. Only then Claude says, as the last line: **"Project state updated and aligned: you can /clear."** If something cannot be aligned now, it says what is missing, without that sentence.

## Archive

On closing, all files of the ticket move from the stages' `output/` folders to
`ticket-archive/<slug>/`. The `output/` folders therefore hold only open tickets.
An abandoned ticket is closed anyway, with "Outcome: cancelled" in the summary.
Archived tickets are history for the owner: they are not used as models for new work.
