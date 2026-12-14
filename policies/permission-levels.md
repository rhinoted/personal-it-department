# Permission levels

What Claude may do on each machine. Claude always works from the agent machine
({{AGENT_MACHINE}}): it has no direct access to the other machines. Everything else goes through the owner.

## Levels

| Level | Who runs commands | What is allowed |
|---|---|---|
| `operative` | Claude, directly | reads and checks freely; changes only as approved plan actions. Only the agent machine (and, if the owner decides so, lab machines Claude reaches from it) |
| `guided` | the owner | Claude proposes exact commands, the owner runs them one at a time and pastes the result |
| `read-only` | the owner | only read-only audits with the department scripts; changes are rare, always with a plan, run by the owner. For machines with the most personal data |
| `lab` | the owner (or a tool inside the machine) | free experiments, always with a snapshot before changes; no personal data inside |
| `guided read-only` | the owner | devices without a shell (router, phone, smart devices): screenshots and checklists only |

When a ticket touches several machines, the most restrictive level applies to actions that span them.

## Machines

Filled in at setup; one row per machine, same names as `inventory/network.md`.

| Machine | Level | Who runs | Notes |
|---|---|---|---|
| {{AGENT_MACHINE}} | operative | Claude | where Claude Code and this project live; ideally a dedicated VM with nothing personal in it |
| example-laptop | guided | owner | fictional example: delete at setup |

Per-machine rules worth writing here, when they apply:
- **Never** lists (e.g. "no SSH from the agent machine to this one", "no automation not started by hand").
- How sudo works (Claude never knows or asks for a password in chat; the owner types it on their machine).
- What must exist before important changes (e.g. a VM snapshot taken by the owner on the host).

## Data transport

{{REPORT_TRANSPORT}}

Do not create direct connections from the agent machine to machines with personal data (no SSH keys, shared folders or sync towards them): the owner decides what passes.

## Exceptions

Hard rule 1 says nothing changes without an approved plan. An exception is allowed only when:
- it is approved once by a plan, with a ticket;
- it is recorded in `../inventory/decisions-log.md`;
- it is listed here with its limits.

None yet. Patterns that work well (see `../inventory/ideas.md`): fixed root-owned routine scripts on the agent machine, run through a sudo rule without parameters; a sandboxed lab user where agents may install freely inside their home.

## Automation

Checks may be automated only when the owner decides to start them and only after being tested by hand. Every timer or service that runs on its own is listed here, with what it may read and where its output goes. None yet.

- Full audit of each machine: {{AUDIT_FREQUENCY}}.
- External backup reminder: see `backup.md`.
