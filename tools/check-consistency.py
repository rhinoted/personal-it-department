#!/usr/bin/env python3
# Personal IT Department: consistency check of the project files, run on the agent machine.
#
# What it does:     checks that links and references between project files are right:
#                   1. Markdown links [text](path) point to files that exist;
#                   2. paths in backticks (`policies/backup.md`, `../../inventory/`) exist;
#                   3. ticket names quoted in the text exist (open in output/ or in ticket-archive/);
#                   4. archive: every closed ticket has its summary and no file of it is left in output/;
#                   5. open tickets: every file in output/ has its *-ticket.md with a "Stage:" line;
#                   6. sheets: the "Last updated" date is not older than the last diary entry.
# What it does NOT: change any file, use the network, or touch other machines.
#                   It does not check files inside ticket-archive/ (history may quote things that are gone).
# Usage:            python3 tools/check-consistency.py
# Result:           "no problems" and exit code 0, or the list of problems and exit code 1.

import re
import sys
from pathlib import Path

VERSION = "check-consistency.py v1"
ROOT = Path(__file__).resolve().parent.parent
EXCLUDED_DIRS = {".git", ".claude", "ticket-archive", "node_modules", "__pycache__"}
TYPES = "audit|install|update|debug|backup|clone|router|lab|brainstorming"
RE_SLUG = re.compile(rf"\b(20\d\d-\d\d-\d\d-(?:{TYPES})-[a-z0-9]+(?:-[a-z0-9]+)*)")
ARTIFACTS = ("ticket", "data", "analysis", "plan", "outcome", "summary", "files")  # "files": a ticket's extra folder
TOP_LEVEL = ("inventory/", "policies/", "tools/", "stages/", "setup/",
             "ticket-archive/", "references/", "output/", ".claude/")
# ticket names used only as examples in the rules (they must not exist)
EXAMPLES = {"2026-01-15-audit-example-laptop", "2026-01-20-install-example-laptop-lynis"}
RE_LINK = re.compile(r"\[[^\]]*\]\(([^)\s]+)\)")
RE_TICKS = re.compile(r"`([^`\n]+)`")
problems = []


def rel(p):
    return str(p.relative_to(ROOT))


def project_files():
    for p in sorted(ROOT.rglob("*")):
        if p.is_file() and not (set(p.relative_to(ROOT).parts) & EXCLUDED_DIRS):
            yield p


def exists(base, text):
    """True if the path exists from the file's folder or from the project root."""
    text = text.split("#")[0].rstrip("/") or "."
    return (base / text).exists() or (ROOT / text).exists()


def looks_like_path(t):
    if any(c in t for c in "<>*{}$|;=, ") or t.startswith(("http", "~", "/", "-")):
        return False   # placeholders, commands, paths on other machines
    if t.rstrip("/") == "output":
        return False   # generic name of the stages' output/ folders
    if t.startswith(("../", "./")):
        return True
    return t.startswith(TOP_LEVEL) and t.count("/") >= 1


def clean_slug(s):
    for artifact in ARTIFACTS:
        if s.endswith("-" + artifact):
            return s[: -len(artifact) - 1]
    return s


# --- existing tickets
archived = {d.name for d in (ROOT / "ticket-archive").iterdir() if d.is_dir()}
open_tickets = {f.name[: -len("-ticket.md")] for f in ROOT.glob("stages/*/output/*-ticket.md")}
existing = archived | open_tickets

# --- 1, 2, 3: links, paths and ticket names in text files
for f in project_files():
    if f.suffix not in (".md", ".sh", ".py", ".ps1", ".html", ".json"):
        continue
    text = f.read_text(encoding="utf-8", errors="replace")
    in_code = False
    for n, line in enumerate(text.splitlines(), 1):
        if line.lstrip().startswith("```"):
            in_code = not in_code
            continue
        if f.suffix == ".md" and not in_code:
            for dest in RE_LINK.findall(line):
                if not dest.startswith(("http", "mailto:", "#")) and not exists(f.parent, dest):
                    problems.append(f"{rel(f)}:{n}: link to a file that does not exist: {dest}")
            for t in RE_TICKS.findall(line):
                if looks_like_path(t) and not exists(f.parent, t):
                    problems.append(f"{rel(f)}:{n}: path that does not exist: {t}")
        for s in RE_SLUG.findall(line):
            s = clean_slug(s)
            if s not in existing and s not in EXAMPLES and not any(e.startswith(s + "-") for e in existing):
                problems.append(f"{rel(f)}:{n}: quoted ticket that does not exist: {s}")

# --- 4: archive
for s in sorted(archived):
    if not (ROOT / "ticket-archive" / s / f"{s}-summary.md").exists():
        problems.append(f"ticket-archive/{s}/: summary missing")
    for left in ROOT.glob(f"stages/*/output/{s}-*.md"):
        problems.append(f"{rel(left)}: ticket already archived, the file was left in output/")

# --- 5: open tickets
for f in sorted(ROOT.glob("stages/*/output/*.md")):
    name = f.name[:-3]
    s = next((name[: -len(a) - 1] for a in ARTIFACTS if name.endswith("-" + a)), None)
    if s is None:
        problems.append(f"{rel(f)}: name does not follow <slug>-<artifact>.md")
    elif s not in open_tickets and s not in archived:
        problems.append(f"{rel(f)}: ticket file {s}-ticket.md missing")
for s in sorted(open_tickets):
    f = next(ROOT.glob(f"stages/*/output/{s}-ticket.md"))
    if not re.search(r"^Stage:", f.read_text(encoding="utf-8"), re.M):
        problems.append(f"{rel(f)}: \"Stage:\" line missing")

# --- 6: sheet date against the diary
for sheet in sorted(ROOT.glob("inventory/*/sheet.md")):
    diary = sheet.with_name("diary.md")
    m = re.search(r"^Last updated: (\d{4}-\d\d-\d\d)", sheet.read_text(encoding="utf-8"), re.M)
    if not m:
        problems.append(f"{rel(sheet)}: \"Last updated: YYYY-MM-DD\" line missing")
        continue
    if diary.exists():
        dates = re.findall(r"^### (\d{4}-\d\d-\d\d)", diary.read_text(encoding="utf-8"), re.M)
        if dates and max(dates) > m.group(1):
            problems.append(f"{rel(sheet)}: \"Last updated\" {m.group(1)} older "
                            f"than the last diary entry ({max(dates)})")

print(f"=== CONSISTENCY CHECK ({VERSION}) ===")
if problems:
    print(f"{len(problems)} problems:")
    for p in problems:
        print("  - " + p)
else:
    print("no problems")
print("=== END OF CHECK ===")
sys.exit(1 if problems else 0)
