# Tools

Read-only scripts, report format and guided procedures used by the stages.

## Files

| File | Use | Who runs it |
|------|-----|-------------|
| `report-format.md` | shape of every report (header, sections, length, end marker) | everyone |
| `audit-linux-user.sh` | Ubuntu/Debian audit without root | Claude on the agent machine; the owner elsewhere |
| `audit-linux-root.sh` | Ubuntu/Debian checks that need root | the owner only, with sudo, after reading it |
| `quick-check.sh` | quick drift check at the start of stage 02 (system, kernel, apt/snap changes since a date, listening services, disks, VMs); no root | Claude on the agent machine; the owner elsewhere |
| `audit-windows.ps1` | Windows audit, read-only | the owner, in PowerShell |
| `router-checklist.md` | guided router review | the owner (screenshots) + a scan run by the owner |
| `status.sh` | open tickets and to-do per machine (`--short` trims them), and a warning when the last external backup is too old; also run by the SessionStart hook | Claude on the agent machine (`status` command) |
| `check-consistency.py` | project consistency: Markdown links, quoted paths, ticket names, archive, open tickets, sheet date vs diary; skips `ticket-archive/` | Claude, at every ticket close (stage 06) and after out-of-ticket edits |

Every script says at the top what it does and what it does not do. Changes go through an `update` ticket and bump the version line (`policies/sources-and-packages.md`, "Department scripts").
