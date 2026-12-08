#!/usr/bin/env python3
"""Count the rows of PARITY.md by status and print the parity figure and the counts line.

Usage: python3 tools/parity_counts.py [--check] [PARITY.md]
Every table row is `| ID | Area | Feature | Status | Notes |`; an id repeated or not matching the in-game harness
pattern fails. --check also fails when the header's figure or counts line differs from the table rows.
"""
import re
import sys
from collections import Counter

ID_PATTERN = re.compile(r"[0-9]*[A-Z][A-Z0-9.-]*[0-9]")
STATUSES = ["Same", "Differs", "Missing", "Untested", "Engine-blocked"]
args = [a for a in sys.argv[1:] if a != "--check"]
check = "--check" in sys.argv[1:]
path = args[0] if args else "PARITY.md"
text = open(path, encoding="utf-8").read()
rows = [ln for ln in text.split("\n") if ln.startswith("| ")]
rows = [r for r in rows if not r.startswith("| ID |")]
count = Counter()
seen = set()
for r in rows:
    parts = r[2:-2].split(" | ", 4)
    if len(parts) != 5 or parts[3] not in STATUSES:
        sys.exit(f"bad row or status in: {r[:100]}")
    if not ID_PATTERN.fullmatch(parts[0]):
        sys.exit(f"row id {parts[0]!r} does not match the harness pattern in: {r[:100]}")
    if parts[0] in seen:
        sys.exit(f"duplicate row id {parts[0]!r}")
    seen.add(parts[0])
    count[parts[3]] += 1
total = sum(count.values())
if total == 0:
    sys.exit("no rows found")
same = count["Same"]
figure = f"Parity: {round(100 * same / total)}% ({same} of {total} rows are Same)"
line = " · ".join(f"{s} {count[s]}" for s in STATUSES)
print(figure)
print(line)
if check:
    pct = round(100 * same / total)
    for needle in (f"**Parity: {pct}%**", f"({same} of {total} rows are Same)", line):
        if needle not in text:
            sys.exit(f"header does not match the rows: missing {needle!r}")
