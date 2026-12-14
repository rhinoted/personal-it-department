# Backups and restore points

## Restore point

Before every change there must be a way back. The plan says which one:

| Machine kind | Restore point before a change |
|---|---|
| Virtual machine | snapshot of the VM (taken by the owner on the host; VM off or paused when the snapshot includes memory) |
| Physical machine | copy of the files touched (`.bak` of the configuration) and, for big changes, a full backup on the external medium |
| Router and devices without a shell | screenshot of the page before changing it (never the configuration backup file in chat) |

Fill in one row per machine at setup when the generic rule is not enough.

## Snapshot is not backup

An internal snapshot lives in the same file as the VM disk. If the file breaks, the host disk
fails or the laptop is stolen, VM and snapshots are lost together. Snapshots are for going back
after a mistake, not for surviving a disaster.

## Strategy

Goal 3-2-1: three copies of important data, on two different media, one outside the house or at least outside the machine.

| What | Copy 1 | Copy 2 | Copy outside the machine |
|---|---|---|---|
| This project | agent machine | local Git | {{PROJECT_OFFSITE}} |
| Personal files | their machine | {{CLOUD_SYNC}} | {{BACKUP_MEDIUM}} |
| Agent machine (whole VM) | its host | snapshots (not enough) | cold copy on {{BACKUP_MEDIUM}} |
| Passwords ({{PASSWORD_MANAGER}}) | — | to be checked | to be checked |

A sync service is not a backup: deletions and files encrypted by ransomware propagate. At least
one copy must update only when the owner decides.

## Reminders

- External backup: every {{BACKUP_REMINDER_DAYS}} days. The date of the last backup is in each machine's sheet (`- Last backup: YYYY-MM-DD`); the `status` command warns when it is overdue.
- Restore test (actually recovering a file): at least once a year.
