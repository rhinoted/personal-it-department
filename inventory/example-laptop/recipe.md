# Recipe: example-laptop

How to rebuild this machine from zero. Fictional, to show the format.

1. Install Ubuntu 24.04 LTS from the official ISO (checksum verified), with full-disk encryption (LUKS).
2. Enable the firewall: `sudo ufw enable` (incoming denied by default).
3. Install the base packages from the official repositories: `sudo apt install virt-manager smartmontools`.
4. Restore personal files from the encrypted external disk.
5. Recreate the agent VM from its cold copy (see the agent machine's recipe).
6. Run the department's audits and update `sheet.md`.
