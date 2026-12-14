# Ideas for the future

Open possibilities, not decided. They become `brainstorming` tickets when needed. The ones below
are patterns that worked in the original department; adapt them, or delete what you do not want.

- **Fixed routine scripts on the agent machine:** a few root-owned scripts without parameters (update from approved sources, restore the firewall to its approved state, clean caches, read-only root checks), allowed by a sudo rule that accepts no arguments. Claude runs them without a new plan; changing them needs a plan. Add an integrity check (sha256 of the installed scripts) and stop if it differs.
- **Snapshot gate on the host:** a user timer on the host picks up requests the agent VM leaves in a queue and runs only fixed verbs (list snapshots, create a disk-only `auto-` snapshot when enough space is free, keep only the last few). No connection from the VM to the host. Lets routine updates have a fresh restore point without the owner.
- **Lab user for agents:** an unprivileged user on the agent machine where coding agents may install and run things freely inside their home, fenced by the system (per-user firewall: internet yes, home LAN and host no; no sudo or polkit; memory limit). The fence itself changes only by plan.
- **Weekly read-only check:** a timer on the agent machine that runs the read-only checks and sends a short, redacted summary to the owner's phone.
- **Claude on the machine with personal data:** a separate unprivileged user with no access to the owner's home, internet only through a proxy with a domain allowlist. A work tool for the owner, not an agent of the department.
- **Which addresses a program contacts:** a small script that watches DNS answers while a program is in use, to decide whether to trust it.
- **A machine outside the home** (e.g. a free cloud VM): external scan of the router, an off-site copy of backups.
- **Password manager hygiene:** native database format, key file, backup of the database, use on several machines.
