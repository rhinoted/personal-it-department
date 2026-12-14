#!/usr/bin/env bash
# Personal IT Department: department status, run on the agent machine in the project folder.
#
# What it does:     reads the open tickets (stages' output/ folders) and the "## Open" section
#                   of each machine's sheet, and prints everything grouped by machine.
# What it does NOT: change any file, use the network, or touch other machines.
# Usage:            bash tools/status.sh           full list
#                   bash tools/status.sh --short   items cut to 110 characters, no sub-items (for the hook)
# Also run by the Claude Code SessionStart hook (.claude/settings.json) at every new conversation.

VERSION="status.sh v1"
BACKUP_DAYS=30   # external backup reminder, in days (policies/backup.md, "Reminders")
SHORT=0; [ "${1:-}" = --short ] && SHORT=1
cd "$(dirname "$0")/.." || exit 1

echo "=== DEPARTMENT STATUS ($VERSION, $(date '+%F %H:%M')) ==="

# --- Open tickets: every *-ticket.md left in the stages' output/ folders
echo
echo "Open tickets"
found=0
for f in stages/*/output/*-ticket.md; do
  [ -e "$f" ] || continue
  found=1
  slug=$(basename "$f" -ticket.md)
  stage=$(grep -m1 '^Stage:' "$f" | sed 's/^Stage: *//')
  # "next" from the last progress line that has one
  next=$(grep '· next:' "$f" | tail -1 | sed 's/.*· next: *//')
  echo "  $slug · stage: $stage"
  [ -n "$next" ] && echo "    next: $next"
done
[ "$found" -eq 0 ] && echo "  none"

# --- To do per machine: "## Open" section of each sheet (with sub-items), plus the last
#     backup line, with a warning when it is older than BACKUP_DAYS
echo
echo "To do per machine"
for sheet in inventory/*/sheet.md; do
  [ -e "$sheet" ] || continue
  machine=$(basename "$(dirname "$sheet")")
  open=$(awk '/^## Open/{inside=1; next} /^## /{inside=0} inside && /^[ \t]*- /' "$sheet")
  backup=$(grep -m1 -iE '^- Last backup' "$sheet")
  [ "$SHORT" = 1 ] && open=$(echo "$open" | grep '^- ' | python3 -c 'import sys
for r in sys.stdin:
    r = r.rstrip("\n"); print(r if len(r) <= 110 else r[:109] + "…")')
  [ -z "$open" ] && [ -z "$backup" ] && continue
  echo "  $machine"
  [ -n "$open" ] && echo "$open" | sed 's/^/    /'
  if [ -n "$backup" ]; then
    warning=""
    backup_date=$(echo "$backup" | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' | head -1)
    if [ -n "$backup_date" ]; then
      days=$(( ( $(date +%s) - $(date -d "$backup_date" +%s) ) / 86400 ))
      [ "$days" -gt "$BACKUP_DAYS" ] && warning=" · OVERDUE: $days days, the limit is $BACKUP_DAYS"
    fi
    echo "    (backup) ${backup#- }$warning"
  fi
done

echo
echo "=== END OF STATUS ==="
