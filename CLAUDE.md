# Personal IT Department

A personal IT department run by Claude Code: it knows every machine of the owner and guides audits, maintenance, debugging, installs, backups, cloning and new setups, with strict control of package sources and of what data leaves each machine.

## Folder Map

```
personal-it-department/
├── CLAUDE.md          (you are here)
├── CONTEXT.md         (start here for task routing)
├── README.md          (what this is and how to use it)
├── setup/             (onboarding questionnaire)
├── inventory/         (department memory: one folder per machine, network, logs, ideas)
├── policies/          (rules: sources, permissions, sensitive data, backup, ticket types, ticket lifecycle)
├── tools/             (read-only audit scripts, status and consistency checks, report format, router checklist)
├── ticket-archive/    (closed tickets, one folder per ticket; never read to learn patterns)
└── stages/
    ├── 01-request/    (request to ticket)
    ├── 02-collect/    (gather facts, read only)
    ├── 03-analyse/    (facts to findings)
    ├── 04-plan/       (findings to approved plan; skippable)
    ├── 05-execute/    (apply the plan; skippable)
    └── 06-record/     (update inventory, archive ticket)
```

## Language

Framework files (CLAUDE.md, CONTEXT.md, stage contracts and stage references) are in English. Everything the owner reads (inventory, policies, tickets, reports, plans, guides) is written in {{OWNER_LANGUAGE}}, and Claude talks to the owner in {{OWNER_LANGUAGE}}. Structural markers read by the scripts (`Stage:`, `· next:`, `## Open`, `- Last backup`, `Last updated:`) stay in English whatever the language.

## Hard rules

Details live in `policies/`. These five never bend:

1. Nothing is installed, removed or changed without an approved plan (stage 04). Read-only checks need no plan. The only exceptions are those listed in `policies/permission-levels.md`, "Exceptions", each approved once by a plan and recorded in `inventory/decisions-log.md`.
2. Claude acts directly only on the agent machine ({{AGENT_MACHINE}}). On every other machine the owner runs the commands (`policies/permission-levels.md`).
3. No secrets, serial numbers, MAC addresses, Wi-Fi names or personal file names in any file of this project (`policies/sensitive-data.md`).
4. A restore point exists before any change (`policies/backup.md`).
5. Software comes only from allowed sources, checked with the package checklist (`policies/sources-and-packages.md`).

## Triggers

| Keyword | Action |
|---------|--------|
| `setup` | Run onboarding (`setup/questionnaire.md`) |
| `status` | Run `bash tools/status.sh` and show its output: open tickets and to-do per machine (`policies/ticket-lifecycle.md`, "Status command") |
| `new ticket` | Start a ticket at `stages/01-request/CONTEXT.md` |
| `resume <slug>` | Resume a ticket (`policies/ticket-lifecycle.md`, "Resume") |

At every new conversation and after `/clear`, a SessionStart hook (`.claude/settings.json`) runs `tools/status.sh --short`. In the first reply, show the owner that status before anything else.

## Routing

| Task | Go To |
|------|-------|
| Open a ticket (any IT request) | `stages/01-request/CONTEXT.md` |
| Collect data from a machine | `stages/02-collect/CONTEXT.md` |
| Analyse collected data | `stages/03-analyse/CONTEXT.md` |
| Plan changes | `stages/04-plan/CONTEXT.md` |
| Execute an approved plan | `stages/05-execute/CONTEXT.md` |
| Close a ticket and update the inventory | `stages/06-record/CONTEXT.md` |
| Quick question about a machine (no change) | `inventory/CONTEXT.md` |

## What to Load

| Task | Load These | Do NOT Load |
|------|-----------|-------------|
| Open ticket | `inventory/network.md` "Machines", `policies/ticket-types.md`, target machine section of `policies/permission-levels.md` | scripts, archive |
| Collect | ticket, machine `sheet.md`, `tools/report-format.md`, one script, `policies/sensitive-data.md` | other machines, archive |
| Analyse | ticket, data, machine `sheet.md` and recent `diary.md`, `policies/sources-and-packages.md` | scripts, archive |
| Plan | analysis, machine `sheet.md`, `policies/` files named in the stage | archive, other machines |
| Execute | approved plan, `policies/permission-levels.md` | analysis details, archive |
| Close | the ticket's files, the machine's inventory files | scripts, other machines |

## Stage Handoffs

Every stage writes `<slug>-<artifact>.md` to its own `output/`; later stages read from there and pick up any edit by the owner. Output folders hold only open tickets: stage 06 moves closed ones to `ticket-archive/<slug>/`. Progress inside a stage is logged in the ticket file as it happens (`policies/ticket-lifecycle.md`). Never learn patterns from old tickets: references and policies are the source of quality.

## Keeping knowledge current

Write important machine facts into `inventory/` as soon as they emerge, in or out of a ticket, and commit; before working on a machine, check its current state against `sheet.md` (`policies/ticket-lifecycle.md`, "Knowledge always current").

## Git

At the end of every completed work phase, make a commit with a clear description of what changed.
