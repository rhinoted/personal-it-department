# Network and machines

Filled in at setup. The rows below are examples: replace them with the real machines.

## Machines

| Name | What it is | System | Role | Permission level |
|---|---|---|---|---|
| {{AGENT_MACHINE}} | VM on a host (recommended) | Ubuntu LTS | where Claude Code and this project live | operative |
| example-laptop | fictional laptop | Ubuntu 24.04 LTS | example of a guided machine | guided |
| router | home router | vendor firmware | home network | guided read-only |

## Who hosts whom

```
Router (home)
└── example-laptop
    └── {{AGENT_MACHINE}} (VM, NAT network)
```

## Connections

| From | To | How | Why |
|---|---|---|---|
| owner | {{AGENT_MACHINE}} | Claude Code session (terminal or Remote Control from a browser) | the owner talks to the department |

Rules: no connection from the agent machine towards machines with personal data; every new connection or exposure is a decision (`decisions-log.md`).

## Exposure

Services reachable from outside each machine (not only localhost), from the last audits. None recorded yet.
