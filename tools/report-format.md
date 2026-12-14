# Report format

Every report that reaches the department, from a script or written by hand, has the same shape,
so it is recognised at once and compared with the previous one.

## Header

```
=== IT DEPARTMENT REPORT ===
machine: <name from inventory/network.md>
type: audit-user | audit-root | audit-windows | quick-check | router | free
date: YYYY-MM-DD HH:MM
script: <script name and version, or "manual">
=== END OF HEADER ===
```

## Body

- Sections start with `## section-name`, in the script's order.
- Facts only, no comments: analysis happens in stage 03.
- Long lists cut (at most 40 lines per list), saying how many lines were left out.
- The whole report under 400 lines, so it fits in one message. If longer, split it into numbered parts (`part 1/2`).
- End: `=== END OF REPORT ===`. If missing, the report was pasted halfway.

## Redaction

Before leaving the machine, the report follows the department's rules on sensitive data
(`policies/sensitive-data.md`). The scripts mask MAC addresses, serials, UUIDs and public IPv6 by
themselves; hand-written reports must be checked.

## Reading notes

- `snap list` with `LC_ALL=C` shows `**` instead of the check mark: it means verified publisher.
- A port on `0.0.0.0` or `[::]` is open on all interfaces; on `127.0.0.1` or `[::1]` only to the machine itself.
- A report without the `=== END OF REPORT ===` line must be asked for again.
