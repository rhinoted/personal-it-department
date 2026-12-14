# Onboarding Questionnaire: Personal IT Department

<!-- Agent instructions: Read this file when the owner types "setup". Ask ALL questions
     below in a single message, showing the default for each so the owner can answer "ok"
     to keep it. Replace the placeholders in the listed files. Then scan the whole workspace
     for remaining "{{" patterns and ask for anything missing.
     Never write secrets, serial numbers, MAC addresses, Wi-Fi names or personal file names
     anywhere (policies/sensitive-data.md), even if the owner types them in an answer. -->

### Q1: Which language should the department speak and write in?
- Placeholder: `{{OWNER_LANGUAGE}}`
- Files: `CLAUDE.md`
- Type: free text
- Default: English
- Derived: if not English, offer to translate the owner-facing files (`policies/`, `inventory/`, `tools/report-format.md`, `tools/router-checklist.md`) now, keeping the structural markers listed in `CLAUDE.md` in English.

### Q2: Which machines should the department look after?
- Placeholder: none (creates files)
- Files: `inventory/network.md`, `inventory/<machine>/`, `policies/permission-levels.md` ("Machines")
- Type: free text, one line per machine: short name, what it is, operating system, role, who hosts it (for VMs)
- Default: none
- Derived: for each machine, create `inventory/<name>/` with `sheet.md`, `diary.md` and `recipe.md` following `inventory/CONTEXT.md` ("New machine"), fill in what is known, set "Last updated" to today, and add its rows to `network.md` and `permission-levels.md`. Then delete the fictional example-laptop folder and the example rows (in `network.md`, `permission-levels.md` and the example line of `inventory/CONTEXT.md`). Unknown facts become items in the sheet's "## Open" section (they will be filled in by the first audit).

### Q3: Which machine is the agent machine (where Claude Code and this project run)?
- Placeholder: `{{AGENT_MACHINE}}`
- Files: `CLAUDE.md`, `policies/permission-levels.md`, `inventory/network.md`
- Type: free text (one of the machines from Q2)
- Default: a dedicated VM with nothing personal in it (recommended: Claude acts directly only there)

### Q4: Permission level of each other machine?
- Placeholder: none (fills the "Machines" table)
- Files: `policies/permission-levels.md`, `inventory/network.md`
- Type: selection per machine, from the "Levels" table: `guided`, `read-only`, `lab`, `guided read-only`
- Default: `read-only` for the machine with the most personal data; `guided` for other computers; `lab` for test VMs; `guided read-only` for router and phones

### Q5: How do reports from the other machines reach the agent machine?
- Placeholder: `{{REPORT_TRANSPORT}}`
- Files: `policies/permission-levels.md`
- Type: free text
- Default: The owner runs the department scripts on the target machine and pastes the output into the Claude Code conversation on the agent machine (for example through Remote Control, opened from that machine's browser). The agent machine never connects to the other machines.

### Q6: Which password manager do you use, and on which machine?
- Placeholder: `{{PASSWORD_MANAGER}}`
- Files: `policies/sensitive-data.md`, `policies/backup.md`
- Type: free text
- Default: a password manager on the main machine

### Q7: Where do you keep independent backups, and how are personal files synced?
- Placeholders: `{{BACKUP_MEDIUM}}`, `{{CLOUD_SYNC}}`, `{{PROJECT_OFFSITE}}` (where this project's copy outside the agent machine lives)
- Files: `policies/backup.md`
- Type: free text
- Default: encrypted external disk; a cloud sync folder; a private Git remote or a cloud drive

### Q8: Every how many days do you want the external backup reminder?
- Placeholder: `{{BACKUP_REMINDER_DAYS}}`
- Files: `policies/backup.md`; also set `BACKUP_DAYS` in `tools/status.sh`
- Type: number
- Default: 30

### Q9: How often should each machine get a full audit?
- Placeholder: `{{AUDIT_FREQUENCY}}`
- Files: `policies/permission-levels.md`
- Type: selection: every month, every two months, every three months
- Default: every month

---

## After Onboarding

1. Replace `{{SETUP_DATE}}` in `inventory/decisions-log.md` with today's date.
2. Scan the workspace for remaining `{{` patterns; ask for any that remain.
3. Run `python3 tools/check-consistency.py` and `bash tools/status.sh`; fix what they report.
4. Commit: `setup completed`.
5. Tell the owner what was configured and propose the first tickets: an `audit` of each machine (starting with the agent machine, which Claude can audit by itself), then a `backup` of the agent machine.
6. Remind the owner of the three commands: `new ticket`, `status`, `resume <slug>`.
