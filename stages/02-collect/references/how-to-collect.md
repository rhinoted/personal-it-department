# How to collect data

## Giving commands to the owner

- One code block per machine, ready to copy, with one comment line per command (in the owner's language) saying what it reads.
- Only read-only commands. If a command needs root, say so and prefer `tools/audit-linux-root.sh`.
- Prefer one script run (`bash audit-linux-user.sh laptop > report.txt`) over many loose commands.
- Say how long it takes and what the owner should paste back (the whole file, or a part).
- Never ask the owner to paste secrets, configuration files with credentials, or personal file listings.

## Moving scripts to other machines

- The owner copies the script from this project (clone, download, or copy from the chat).
- Always give the `sha256sum` computed on the agent machine so the owner can compare it before running.
- The owner reads the script before running it: every script says at the top what it does and what it does not do.

## Per machine

| Machine | How facts arrive |
|---------|------------------|
| Agent machine | Claude runs the commands in its own shell |
| Linux machines | the owner runs the script and pastes the output (see `policies/permission-levels.md`, "Data transport") |
| Windows machines | the owner runs `audit-windows.ps1` in PowerShell and pastes `report.txt` |
| Router and devices without a shell | the owner sends screenshots (passwords covered) and scan output, following `tools/router-checklist.md` |

## Receiving pasted output

- Save it immediately, before analysing: an interrupted conversation must not lose it.
- If the header names a different machine or the end marker is missing, ask again.
- Redact anything the script did not mask (follow `policies/sensitive-data.md`) before saving.
