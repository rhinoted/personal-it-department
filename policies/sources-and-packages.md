# Sources and packages

Every program installed on a machine of the department must come from an allowed source and
pass the checklist. This binds Claude and is advice for the owner.

## Allowed sources

In order of preference. Use the first source that offers the program in a suitable version.

### Ubuntu and Debian-based Linux

1. **Official distribution repositories** with `apt` (for Ubuntu: main, universe, restricted, multiverse, security, updates). Signed, with automatic security updates.
2. **Snap from a verified publisher** (✓ or ✪ next to the publisher's name; `**` in `snap list` with `LC_ALL=C`).
3. **The vendor's official apt repository**, added with its GPG key in `/etc/apt/keyrings/` and a `signed-by` line (never global keys in `trusted.gpg`). Only well-known vendors (e.g. Google, Microsoft, Docker, Mozilla).
4. **Flatpak from Flathub, verified app** ("verified" badge).
5. **Package or binary from the vendor's official site**, downloaded over HTTPS, with signature or checksum verified.
6. **PyPI / npm / other language managers**: only inside an isolated project environment (venv, project folder), never `sudo pip` or system-wide `npm -g`; pinned version; checklist done.

### Windows

1. **winget** packages whose publisher is the vendor itself, or the **Microsoft Store**.
2. Installer from the vendor's **official site**, digitally signed (Properties → Digital Signatures).

### macOS

1. **Mac App Store**.
2. Installer from the vendor's **official site**, signed and notarized (Gatekeeper does not warn).
3. **Homebrew** core formulae and casks from known vendors; third-party taps only with a ticket and a full checklist.

### Claude Code and Anthropic tools

Only from the official documentation (code.claude.com/docs, docs.anthropic.com) and Anthropic's domains.

## Package checklist

Before proposing a new program, the plan answers every point:

| Check | Question | Warning sign |
|---|---|---|
| Need | Is it really needed? Does something already installed do it? | duplicates |
| Source | Which allowed source, and why not a source higher up? | source not in the list |
| Publisher | Who publishes it? The original project or someone repackaging it? | unverified third-party snap/flatpak |
| Maintenance | Are the latest release and commit recent? | idle for more than a year |
| Reach | Is it widely used? Is it in a distribution's repositories? | very few users, name close to a famous package (typosquatting) |
| Vulnerabilities | Known open CVEs for the proposed version? | serious unfixed CVEs |
| Integrity | Signature or checksum verifiable? | no way to verify |
| Permissions | What does it need (root, network, home access, services at boot)? | disproportionate requests |
| Version | Can the version be pinned? | "latest" only |
| Exit | How is it fully uninstalled? | undocumented removal |

The answers go into the plan and, after the install, into `inventory/installs-log.md`.

## Forbidden

- `curl ... | bash` (or `| sh`, `| sudo bash`) without first saving the script to a file and reading it.
- Adding PPAs or private repositories without a ticket with a complete checklist.
- `sudo pip install`, `sudo npm install -g`, `pip install --break-system-packages`.
- Cracked software, "activators", keygens, downloads from unofficial mirror sites.
- Disabling signatures, checks or security updates to make an install work.
- Running untrusted downloaded files from inside the folder they were extracted to.
- Third-party Claude Code skills or plugins inside this project: unverified code in the very project that verifies sources.

## Updates

- Distribution security updates: automatic (e.g. `unattended-upgrades` on Ubuntu).
- Major updates (new OS release, new BIOS or firmware, new version of a critical program): always with a ticket, release notes read and a restore point.

## Department scripts

- The scripts in `tools/` only read. Every change goes through an `update` ticket and bumps the script's version line (`vN`).
- Before running a script on another machine, the owner compares its `sha256sum` with the one computed on the agent machine.
