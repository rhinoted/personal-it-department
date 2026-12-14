# example-laptop: fictional laptop (example)

Last updated: 2026-01-15 (first audit)

This machine does not exist: it shows what a sheet looks like. Copy this folder for each real machine at setup, then delete it.

## Role
- Everyday laptop; hosts the agent VM.
- Permission level: guided (the owner runs commands; `policies/permission-levels.md`).

## Hardware
- Generic 14" laptop, 8 cores, 32 GB RAM, 1 TB NVMe.

## System
- Ubuntu 24.04 LTS, kernel 6.8 (generic).
- Desktop: GNOME on Wayland.

## Security
- Disk: LUKS2 full-disk encryption.
- Firewall: ufw active, incoming denied.
- SSH server: not installed.
- Secure Boot: on.
- Automatic security updates: on (`unattended-upgrades`).

## Software
- From apt: libvirt + virt-manager (hosts the agent VM), smartmontools.
- Snaps: firefox (Mozilla ✓).
- Nothing outside the package managers.

## Network
- Wi-Fi to the home router, DHCP; no service listening outside localhost.

## Backup
- Personal files: cloud sync folder plus a cold copy on an encrypted external disk.
- Last backup: 2026-01-10 (external disk, by hand)

## Open
- Firmware update available for the NVMe disk: read the release notes, then an `update` ticket.
- Old snap revisions kept (3 per snap): lower to 2 if space is short.

## Last audit
- 2026-01-15: overall fine; one minor finding (old snap revisions), one to plan (disk firmware).
