#!/usr/bin/env bash
# Personal IT Department: audit of an Ubuntu/Debian machine WITHOUT root privileges.
#
# What it does:     reads the state of the system and prints it as a text report.
# What it does NOT: change anything, use sudo, read users' homes, or send the report anywhere.
#                   Only network use: `snap refresh --list` asks the Snap Store for updates,
#                   `fwupdmgr get-updates` asks LVFS for firmware updates.
# Usage:            bash audit-linux-user.sh <machine> > report.txt
# Redaction:        MAC addresses, serial numbers, UUIDs and public IPv6 are masked at the end.

VERSION="audit-linux-user.sh v2"
MACHINE="${1:-unknown}"
export LC_ALL=C

section() { printf '\n## %s\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }   # true if the command exists

redact() {
  sed -E \
    -e 's/\x1b\[[0-9;]*m//g' \
    -e 's/([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}/[MAC]/g' \
    -e 's/\b[0-9a-fA-F:]+:[0-9a-fA-F]{0,2}[fF][fF]:[fF][eE][0-9a-fA-F]{2}:[0-9a-fA-F]{1,4}\b/[IPV6-WITH-MAC]/g' \
    -e 's/\b[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}\b/[UUID]/g' \
    -e 's/(^|[^0-9a-fA-F:])[23][0-9a-fA-F]{3}:[0-9a-fA-F:]{4,}(\/[0-9]+)?/\1[PUBLIC-IP]/g' \
    -e '/[Ss]erial/s/:.*/: [SERIAL]/'
}

{
echo "=== IT DEPARTMENT REPORT ==="
echo "machine: $MACHINE"
echo "type: audit-user"
echo "date: $(date '+%Y-%m-%d %H:%M')"
echo "script: $VERSION"
echo "user: $(id -un) (groups: $(id -Gn))"
echo "=== END OF HEADER ==="

section "system"
. /etc/os-release 2>/dev/null && echo "os: $PRETTY_NAME"
echo "kernel: $(uname -r)"
echo "virtualization: $(systemd-detect-virt 2>/dev/null || echo none)"
for f in sys_vendor product_name product_version bios_version bios_date; do
  [ -r /sys/class/dmi/id/$f ] && echo "$f: $(cat /sys/class/dmi/id/$f)"
done
echo "boot: $(uptime -s 2>/dev/null) ($(uptime -p 2>/dev/null))"
[ -f /var/run/reboot-required ] && echo "REBOOT REQUIRED: yes" || echo "reboot required: no"

section "resources"
echo "cpu: $(lscpu 2>/dev/null | sed -n 's/^Model name: *//p') ($(nproc) threads)"
free -h | sed -n '1,2p'
df -h -x tmpfs -x devtmpfs -x squashfs -x overlay -x efivarfs 2>/dev/null
lsblk -o NAME,TYPE,FSTYPE,SIZE,MOUNTPOINTS 2>/dev/null | grep -v ' loop '

section "updates"
stamp=/var/lib/apt/periodic/update-success-stamp
[ -e $stamp ] && echo "last successful apt update: $(date -r $stamp '+%Y-%m-%d %H:%M')"
echo "upgradable apt packages: $(apt list --upgradable 2>/dev/null | grep -c upgradable)"
apt list --upgradable 2>/dev/null | grep -i security | head -20
echo "--- automatic updates:"
cat /etc/apt/apt.conf.d/20auto-upgrades 2>/dev/null | grep -v '^//'
systemctl is-active unattended-upgrades 2>/dev/null | sed 's/^/unattended-upgrades: /'
if have snap; then echo "--- snaps with a pending update:"; snap refresh --list 2>&1 | head -15; fi

section "apt sources"
grep -rhE '^\s*(deb |URIs:|Suites:|Signed-By:)' /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null | sed 's/^\s*//' | sort -u
echo "--- global non-distribution keys (not advised: prefer /etc/apt/keyrings + signed-by):"
{ [ -s /etc/apt/trusted.gpg ] && echo "trusted.gpg"; ls -1 /etc/apt/trusted.gpg.d/ 2>/dev/null; } | grep -vE '^(ubuntu|debian)-' | grep . || echo "none"
echo "--- keys in /etc/apt/keyrings:"; ls -1 /etc/apt/keyrings 2>/dev/null
echo "--- installed packages: $(dpkg-query -f '.\n' -W 2>/dev/null | wc -l)"
echo "--- packages that come from no repository (installed by hand):"
apt list --installed 2>/dev/null | grep -E '\[installed,local\]' | cut -d/ -f1 | head -40

section "snap"
echo "(verified publisher: ** or check mark; * = starred publisher; nothing = private)"
have snap && snap list 2>/dev/null
section "flatpak"
have flatpak && flatpak list --columns=application,version,origin 2>/dev/null || echo "flatpak not installed"

section "programs outside the package managers"
echo "--- /opt:"; ls -1 /opt 2>/dev/null
echo "--- /usr/local/bin:"; ls -1 /usr/local/bin 2>/dev/null | head -40

section "services"
echo "--- running services:"
systemctl list-units --type=service --state=running --no-pager --no-legend --plain 2>/dev/null | awk '{print $1}'
echo "--- failed services:"
systemctl list-units --state=failed --no-pager --no-legend --plain 2>/dev/null
echo "--- timers:"
systemctl list-timers --all --no-pager --no-legend 2>/dev/null | awk '{print $(NF-1), $NF}'
echo "--- system cron:"; ls -1 /etc/cron.d 2>/dev/null
echo "--- graphical autostart (system):"; ls -1 /etc/xdg/autostart 2>/dev/null

section "network"
ip -brief addr 2>/dev/null
ip route show default 2>/dev/null
have resolvectl && resolvectl dns 2>/dev/null | grep -v '^Link.*: *$'
have nmcli && nmcli -t -f TYPE,STATE device 2>/dev/null
echo "--- listening ports (all):"
ss -tulnH 2>/dev/null | awk '{print $1, $5}' | sort -u
echo "--- ports reachable from outside (not only localhost):"
ss -tulnH 2>/dev/null | awk '{print $1, $5}' | grep -vE ' (127\.[0-9.]+(%[a-z0-9]+)?|\[::1\]|\[?::ffff:127[^ ]*):' | sort -u

section "firewall"
systemctl is-active ufw 2>/dev/null | sed 's/^/ufw service: /'
grep -h '^ENABLED' /etc/ufw/ufw.conf 2>/dev/null
echo "(rules are readable only by root: see audit-linux-root.sh)"

section "security"
echo "apparmor: $(cat /sys/module/apparmor/parameters/enabled 2>/dev/null || echo ?)"
have mokutil && echo "secure boot: $(mokutil --sb-state 2>&1 | head -1)"
echo "encrypted disks (LUKS): $(lsblk -o FSTYPE 2>/dev/null | grep -c crypto_LUKS)"
echo "swap: $(swapon --show=NAME,TYPE --noheadings 2>/dev/null | tr '\n' ' ')"
echo "--- users with a login shell:"
getent passwd | awk -F: '$3==0 || ($3>=1000 && $3<65534 && $7 !~ /(nologin|false)$/) {print $1, "uid=" $3, $7}'
echo "--- groups with admin-like powers (sudo, adm, docker, lxd, libvirt, kvm):"
for g in sudo admin wheel adm docker lxd libvirt kvm; do getent group $g; done
echo "--- home permissions:"
ls -ld /home/* 2>/dev/null | awk '{print $1, $3, $NF}'
echo "--- ssh server: $(systemctl is-active ssh 2>/dev/null)"
grep -hiE '^\s*(Port|PermitRootLogin|PasswordAuthentication|KbdInteractiveAuthentication|PubkeyAuthentication|AllowUsers|ListenAddress)\b' \
  /etc/ssh/sshd_config /etc/ssh/sshd_config.d/*.conf 2>/dev/null
echo "--- GDM automatic login:"; grep -hi 'AutomaticLogin' /etc/gdm3/custom.conf 2>/dev/null | grep -v '^#' || echo "not configured"

section "virtualization"
if have virsh; then
  echo "--- user session:"; virsh -c qemu:///session list --all 2>&1 | sed '/^$/d'
  echo "--- system:"; virsh -c qemu:///system list --all 2>&1 | sed '/^$/d'
else echo "libvirt not installed"; fi

section "firmware"
if have fwupdmgr; then timeout 60 fwupdmgr get-updates --no-unreported-check </dev/null 2>&1 | grep -viE 'guid|serial|idle|^see https' | head -25
else echo "fwupdmgr not installed"; fi

echo
echo "=== END OF REPORT ==="
} 2>/dev/null | redact
