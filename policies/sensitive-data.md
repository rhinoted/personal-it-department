# Sensitive data

Everything that enters this project ends up in Git and in any backup of this folder. Everything
that passes through the chat goes to the AI provider's servers. So data is cleaned **before**
it leaves the machine where it was produced.

## Redaction rules

Must never appear in reports, tickets, inventory or chat:

| Data | Replace with |
|---|---|
| Passwords, tokens, API keys, private keys, recovery codes | never written: only "entry X in {{PASSWORD_MANAGER}}" |
| Serial numbers (PC, disk, motherboard, OS licence) | `[SERIAL]` |
| MAC addresses | `[MAC]` |
| Wi-Fi network names (SSID) | `[WIFI]` |
| Public IPv6 addresses and the home public IP | `[PUBLIC-IP]` |
| Names of personal files and folders (documents, photos, bank, clients) | `[PERSONAL-FILE]` |
| Emails, phone numbers, client names | `[PERSONAL-DATA]` |
| Content of config files with credentials (rclone.conf, router backup, .env) | never read, never copied |

Allowed: hardware and software models and versions, security configuration, ports and services,
private IP addresses (192.168.x.x, 10.x.x.x), user names and machine names.

## Where secrets live

- Passwords and credentials: only in {{PASSWORD_MANAGER}}.
- Keys used by programs on the agent machine: only in `.env` files (excluded from Git and backups), with a `.env.example` without values.
- This project does not and will never contain a `.env`: it does not need one.

## If a secret ends up where it should not

1. Stop and tell the owner.
2. Consider it compromised: change it at the source (new password, new key).
3. Remove it from the file; if it was already committed, decide with the owner whether to rewrite Git history.
4. Note the incident in the machine's diary, without the secret.
