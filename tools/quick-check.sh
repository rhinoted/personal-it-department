#!/usr/bin/env bash
# Personal IT Department: quick check of an Ubuntu/Debian machine before working on it.
#
# What it does:     prints a short report of the facts that change most often (system, kernel,
#                   updates installed since a date, listening services, disks, VMs), so Claude
#                   can compare them with the machine's sheet and see what changed.
# What it does NOT: change anything, use sudo, read users' homes, or send the report anywhere.
#                   Only network use: `snap refresh --list` asks the Snap Store for updates.
# Usage:            bash quick-check.sh <machine> [YYYY-MM-DD]
#                   <machine>    = name from inventory/network.md
#                   YYYY-MM-DD   = the sheet's "Last updated" date: lists what apt and snap changed
#                                  since that day (default: last 30 days)
# Redaction:        MAC addresses, serial numbers, UUIDs and public IPv6 are masked at the end.

VERSION="quick-check.sh v2"
MACHINE="${1:-unknown}"
SINCE="${2:-$(date -d '30 days ago' '+%Y-%m-%d')}"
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
echo "type: quick-check"
echo "date: $(date '+%Y-%m-%d %H:%M')"
echo "script: $VERSION (changes since $SINCE)"
echo "=== END OF HEADER ==="

section "system"
. /etc/os-release 2>/dev/null && echo "os: $PRETTY_NAME"
echo "kernel: $(uname -r)"
echo "boot: $(uptime -s 2>/dev/null)"
[ -f /var/run/reboot-required ] && echo "REBOOT REQUIRED: yes" || echo "reboot required: no"

section "apt changes since $SINCE"
# history.log may be unreadable without the adm group: if so, say it
if ls /var/log/apt/history.log* >/dev/null 2>&1 && zcat -f /var/log/apt/history.log* >/dev/null 2>&1; then
  ops=$(zcat -f /var/log/apt/history.log* 2>/dev/null | awk -v since="$SINCE" '
    /^Start-Date:/ { d=$2; ok=(d>=since) }
    ok && /^(Install|Upgrade|Remove|Purge):/ {
      action=$1; sub(/:$/,"",action); $1=""
      n=split($0, p, /\), /)
      for (i=1;i<=n;i++) { x=p[i]; sub(/^ +/,"",x); sub(/:[a-z0-9]+ \(/," (",x); if (x !~ /\)$/) x=x")"; print d" "action" "x }
    }' | sort -u)
  # automatic dependencies are only counted: chosen programs and upgrades are what matters
  auto=$(printf '%s\n' "$ops" | grep -c 'Install .*, automatic)')
  # first chosen installs and removals, then upgrades
  ops=$(printf '%s\n' "$ops" | grep -v 'Install .*, automatic)' | grep . | awk '$2!="Upgrade"'; printf '%s\n' "$ops" | awk '$2=="Upgrade"')
  total=$(printf '%s' "$ops" | grep -c .)
  echo "operations: $total (plus $auto automatic dependencies, not listed)"
  printf '%s\n' "$ops" | head -40
  [ "$total" -gt 40 ] && echo "... ($((total-40)) lines left out)"
else
  echo "apt log not readable by this user"
fi
echo "upgradable apt packages: $(apt list --upgradable 2>/dev/null | grep -c upgradable)"

if have snap; then
  section "snap"
  echo "--- recent operations (snap changes keeps only recent ones):"
  snap changes 2>/dev/null | tail -10
  echo "--- pending:"; snap refresh --list 2>&1 | head -10
fi

section "listening services"
ss -tulnH 2>/dev/null | awk '{print $1, $5}' | sort -u | head -40

section "failed services"
systemctl --failed --no-legend 2>/dev/null | head -20
echo "(end of list)"

section "disks"
df -h -x tmpfs -x devtmpfs -x squashfs -x overlay -x efivarfs 2>/dev/null

if have virsh; then
  section "virtual machines"
  echo "--- system libvirt:"; virsh -c qemu:///system list --all 2>&1 | head -15
  echo "--- user session libvirt:"; virsh -c qemu:///session list --all 2>&1 | head -15
fi

echo
echo "=== END OF REPORT ==="
} 2>&1 | redact
