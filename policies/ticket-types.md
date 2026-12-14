# Ticket types

Every ticket has a type. The type says which stages are skipped and which extra references are loaded.

| Type | When | Stages skipped | Extra references |
|---|---|---|---|
| `audit` | security and state check of a machine | 04 and 05 if nothing needs fixing | the machine's audit script in `tools/` |
| `install` | install or remove a program | none | `sources-and-packages.md` in full |
| `update` | update system, programs, firmware | none | official release notes; `backup.md` |
| `debug` | something does not work | none | the machine's `diary.md` in full |
| `backup` | create, verify or restore backups and snapshots | 02 if the state is already known | `backup.md` in full |
| `clone` | rebuild, duplicate or prepare a new machine | none | the machine's `recipe.md` |
| `router` | review or change the router | 05 if it is only a review | `tools/router-checklist.md` |
| `lab` | experiments on a lab machine or user | case by case | the lab machine's `sheet.md` |
| `brainstorming` | ideas, comparing solutions, new setups | 02 (often), 05 | `inventory/ideas.md` |

## Several machines

A ticket may cover several machines (e.g. backup of a VM from its host to an external disk). The
ticket lists all of them, each with its permission level; the most restrictive level applies to
actions that touch several machines.

## New types

Add a row to this table, add the type to `TYPES` in `tools/check-consistency.py`, and record the decision in `inventory/decisions-log.md`.
