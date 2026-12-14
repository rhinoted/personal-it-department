#!/usr/bin/env bash
# Personal IT Department: checks that need root, on an Ubuntu/Debian machine.
#
# Read it all before running it. Every block is commented.
#
# What it does:     reads security settings visible only to root and prints them.
# What it does NOT: change any file, install anything, use the network,
#                   or enter /home, /root, /media, /mnt (your data stays out).
# Usage:            sudo bash audit-linux-root.sh <machine> > report-root.txt
# Redaction:        MAC addresses, serial numbers, UUIDs and public IPv6 are masked at the end.

VERSION="audit-linux-root.sh v2"
MACHINE="${1:-unknown}"
export LC_ALL=C

if [ "$(id -u)" -ne 0 ]; then
  echo "Run this script with sudo: sudo bash $0 $MACHINE" >&2
  exit 1
fi

section() { printf '\n## %s\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }

# Folders never touched by the disk searches.
SKIP=( -path /home -o -path /root -o -path /media -o -path /mnt -o -path /proc -o -path /snap -o -path /var/lib/snapd )

redact() {
  sed -E \
    -e 's/\x1b\[[0-9;]*m//g' \
    -e 's/([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}/[MAC]/g' \
    -e 's/\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b/[UUID]/g' \
    -e 's/(^|[^0-9a-fA-F:])[23][0-9a-fA-F]{3}:[0-9a-fA-F:]{4,}(\/[0-9]+)?/\1[PUBLIC-IP]/g' \
    -e '/[Ss]erial/s/:.*/: [SERIAL]/'
}

{
echo "=== IT DEPARTMENT REPORT ==="
echo "machine: $MACHINE"
echo "type: audit-root"
echo "date: $(date '+%Y-%m-%d %H:%M')"
echo "script: $VERSION"
echo "=== END OF HEADER ==="

# Firewall: is it on? which rules?
section "firewall"
have ufw && ufw status verbose
have nft && { echo "--- nftables tables:"; nft list tables; }

# SSH: the configuration really in force (not only what the files say).
section "ssh (effective configuration)"
if have sshd; then
  sshd -T 2>/dev/null | grep -iE '^(port|listenaddress|permitrootlogin|passwordauthentication|kbdinteractiveauthentication|pubkeyauthentication|allowusers|allowgroups|x11forwarding|maxauthtries) '
else echo "ssh server not installed"; fi

# sudo: who can become admin, and who without a password.
section "sudo"
echo "--- files in /etc/sudoers.d:"; ls -1 /etc/sudoers.d
echo "--- rules without password (NOPASSWD):"
grep -rh 'NOPASSWD' /etc/sudoers /etc/sudoers.d 2>/dev/null | grep -v '^\s*#' || echo "none"

# Accounts: empty passwords, other users with root powers.
section "accounts"
echo "--- users with an empty password:"; awk -F: '$2=="" {print $1}' /etc/shadow; echo "(end of list)"
echo "--- users with uid 0 besides root:"; awk -F: '$3==0 && $1!="root" {print $1}' /etc/passwd; echo "(end of list)"

# Failed logins in the last 7 days (counts and last lines only).
section "failed logins (7 days)"
echo "failed attempts: $(journalctl --since '-7 days' --no-pager -q 2>/dev/null | grep -ciE 'authentication failure|failed password')"
journalctl --since '-7 days' --no-pager -q 2>/dev/null | grep -iE 'authentication failure|failed password' | tail -5

# AppArmor: are programs confined?
section "apparmor"
have aa-status && aa-status 2>/dev/null | grep -E 'profiles are|processes (are|have)'

# Disk encryption: LUKS version and algorithms (no secret is read).
section "luks"
for dev in $(lsblk -pnro NAME,FSTYPE | awk '$2=="crypto_LUKS"{print $1}'); do
  echo "--- $dev"
  cryptsetup luksDump "$dev" 2>/dev/null | grep -E '^(Version|Keyslots|Tokens)|cipher:|PBKDF:|^\s+[0-9]+: luks2' | sort -u
done

# Secure boot and kernel protection.
section "boot"
have mokutil && mokutil --sb-state 2>&1 | head -1
[ -r /sys/kernel/security/lockdown ] && echo "lockdown: $(cat /sys/kernel/security/lockdown)"

# Files with dangerous permissions outside personal folders.
section "special permissions"
echo "--- SUID programs (run as root) outside the standard paths:"
find / -xdev \( "${SKIP[@]}" \) -prune -o -type f -perm -4000 -print 2>/dev/null \
  | grep -vE '^/(usr/(bin|sbin|lib|libexec)|bin|sbin)/' || echo "none"
echo "--- world-writable files in /etc:"
find /etc -xdev -type f -perm -0002 2>/dev/null || true
echo "(end of list)"

# System virtual machines (libvirt): VMs, snapshots, networks, disks.
section "virtualization (system)"
if have virsh; then
  virsh -c qemu:///system list --all
  for vm in $(virsh -c qemu:///system list --all --name); do
    echo "--- snapshots of $vm:"; virsh -c qemu:///system snapshot-list "$vm" --tree 2>&1
    for disk in $(virsh -c qemu:///system domblklist "$vm" --details | awk '$2=="disk"{print $4}'); do
      have qemu-img && qemu-img info -U "$disk" 2>/dev/null | grep -E '^(image|virtual size|disk size|backing file)'
    done
  done
  echo "--- networks:"; virsh -c qemu:///system net-list --all
else echo "libvirt not installed"; fi

# Disk health, if the tools are there (they are not installed by this script).
section "disk health"
if have smartctl; then for d in $(lsblk -dnpo NAME,TYPE | awk '$2=="disk"{print $1}'); do echo "$d: $(smartctl -H "$d" 2>/dev/null | grep -iE 'result|status')"; done
else echo "smartctl not installed (package smartmontools)"; fi

# Latest automatic security updates.
section "automatic updates"
tail -5 /var/log/unattended-upgrades/unattended-upgrades.log 2>/dev/null || echo "log not found"

echo
echo "=== END OF REPORT ==="
} 2>/dev/null | redact
