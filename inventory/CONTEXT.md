# Inventory

The department memory. Important machine facts are written here as soon as they emerge, in or out of a ticket (`policies/ticket-lifecycle.md`, "Knowledge always current"); stage 06 completes the update when a ticket closes. Stages read the files they need.

## Files

| File | Contains | Load for |
|------|----------|----------|
| `network.md` | machine list and roles, who hosts whom, connections, exposure | opening tickets ("Machines"), network questions |
| `<machine>/sheet.md` | current state of one machine | any ticket on that machine |
| `<machine>/diary.md` | dated history: interventions, problems and fixes | debug tickets, analysis (last entries) |
| `<machine>/recipe.md` | how to rebuild the machine from zero | clone and backup tickets |
| `installs-log.md` | every install/removal with source and how to undo it | installs, audits of sources |
| `decisions-log.md` | decisions and reasons | brainstorming, policy changes |
| `ideas.md` | open possibilities for the future | brainstorming |

Machines: one folder per machine, named as in `network.md`.
Example (delete at setup): the example-laptop folder is a fictional machine that shows the layout.

## Sheet markers

`tools/status.sh` and `tools/check-consistency.py` read these lines of every `sheet.md`; keep them in English:
- `Last updated: YYYY-MM-DD` near the top;
- a `## Open` section with one `- ` item per thing to do;
- a `- Last backup: YYYY-MM-DD ...` line (in the "Backup" section).

## New machine

A new folder `<machine>/` with three files:
- `sheet.md`: title `# <machine>: <what it is>`, then `Last updated: YYYY-MM-DD`, then the sections Role (with the permission level), Hardware, System, Security, Software, Network, Backup (with `- Last backup: YYYY-MM-DD ...` or `- Last backup: none yet`), Open, Last audit. Unknown facts go under Open until the first audit.
- `diary.md`: title `# Diary: <machine>`, then dated entries in the format of `stages/06-record/references/updating-inventory.md`.
- `recipe.md`: title `# Recipe: <machine>`, numbered steps to rebuild the machine from zero.

## Quick questions

To answer a question about a machine without opening a ticket: read its `sheet.md` (and `network.md` if it is about connections). Do not change anything.
