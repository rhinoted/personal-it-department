# Personal IT Department

A folder that turns [Claude Code](https://code.claude.com/docs) into a careful IT department for your own machines: laptops, VMs, the router, a Windows box. It keeps a memory of every machine, runs every job as a ticket through the same six stages, and never changes anything without a plan you approved.

It is plain Markdown and a few read-only scripts. No server, no framework, no database.

> **A personal experiment.** I built this for my own machines and use it every day. I'm sharing the empty template for fun and to meet people who tinker with similar things. No warranty, no support promises: issues and ideas are welcome, answers come when I have time.

## The idea

- **Claude lives on one machine only.** The "agent machine" (ideally a dedicated VM with nothing personal in it) is the only place where Claude runs commands. On every other machine *you* run the commands Claude proposes and paste the output back. No SSH keys, no shared folders towards the machines with your personal data.
- **Every job is a ticket.** Audit, install, update, debug, backup, clone, router review, lab experiment, brainstorming: all go through the same pipeline, and every stage leaves a file you can read and edit.
- **Nothing changes without a plan.** Read-only checks are free. Any change needs a restore point, exact commands, a verification and a rollback, and your approval action by action.
- **Software only from allowed sources.** Official repositories first, verified publishers, a ten-point package checklist, and a short list of forbidden habits (`curl | bash`, `sudo pip`, unverified PPAs...).
- **Data is cleaned before it leaves a machine.** The audit scripts mask MAC addresses, serials, UUIDs and public IPv6; the rules forbid secrets, Wi-Fi names and personal file names anywhere in the project.
- **A living inventory.** One folder per machine: `sheet.md` (how it is now), `diary.md` (what happened), `recipe.md` (how to rebuild it). Claude writes important facts there as soon as they emerge, and checks the machine against its sheet before working on it.

## The pipeline

```
01 request → 02 collect → 03 analyse → 04 plan → 05 execute → 06 record
```

| Stage | What happens | Changes anything? |
|---|---|---|
| 01 request | your request becomes a ticket: machine, type, goal, done criteria, permission level | no |
| 02 collect | read-only scripts and commands; output saved redacted | no |
| 03 analyse | diff against the machine's sheet, findings by severity, source checks | no |
| 04 plan | restore point first, then one reversible action at a time; you approve each | no |
| 05 execute | step by step, logged before and after each step; stops at the first surprise | yes, only approved actions |
| 06 record | inventory updated, ticket archived, consistency check, commit | project files only |

Stages 04 and 05 are skipped when there is nothing to change (e.g. a clean audit).

## Quick start

1. Put this folder on the machine where Claude Code will run (a VM is recommended).
2. `git init` (if you cloned it, it is already a repository).
3. Open Claude Code in the folder and type `setup`. Answer the questions in one go: language, machines, which one is the agent machine, permission levels, backups.
4. Then:

| Type | What happens |
|---|---|
| `new ticket` (or just describe what you need) | opens a ticket |
| `status` | open tickets, to-do per machine, overdue backups (also shown at every new conversation) |
| `resume <slug>` | picks a ticket up where it stopped, even in a new conversation |

A good first ticket: `audit` of the agent machine, which Claude can run by itself.

## What's inside

```
CLAUDE.md            hard rules, triggers, routing (always loaded)
CONTEXT.md           task routing
setup/               onboarding questionnaire
inventory/           one folder per machine (a fictional example-laptop shows the layout), network, logs, ideas
policies/            sources and packages, permission levels, sensitive data, backup, ticket types, ticket lifecycle
tools/               audit scripts (Linux user, Linux root, Windows), quick drift check, status, consistency check
stages/01..06/       stage contracts (CONTEXT.md), references, output/ for open tickets
ticket-archive/      closed tickets
```

Every script says at the top what it does and what it does not do. Read it before you run it, and compare its `sha256sum` with the copy on the agent machine.

## Credits

The structure follows the **Interpretable Context Methodology (ICM)** by Jake Van Clief: numbered stage folders, layered `CLAUDE.md` / `CONTEXT.md` context, stage contracts with inputs, process, checkpoints, audit and outputs, and a one-time setup questionnaire. Repository: <https://github.com/RinDig/Interpretable-Context-Methodology> (MIT); paper: <https://arxiv.org/abs/2603.16021>. This project is not affiliated with ICM or with Anthropic.

## License

MIT, see [LICENSE](LICENSE).
