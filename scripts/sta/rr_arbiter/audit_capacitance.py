#!/usr/bin/env python3
import os
import re
import sys
from pathlib import Path

if len(sys.argv) != 2:
    sys.exit("Usage: audit_capacitance.py <net_inventory.rpt>")

report = Path(sys.argv[1]).read_text()
liberty = Path(os.environ["SKY130_LIB"]).read_text()

num = r"[-+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][-+]?\d+)?"

def block_after(text, match):
    start = match.end() - 1
    if start < 0:
        raise ValueError("Missing opening brace")
    depth = 0
    for i in range(start, len(text)):
        if text[i] == "{":
            depth += 1
        elif text[i] == "}":
            depth -= 1
            if depth == 0:
                return text[start + 1:i]
    raise ValueError("Unbalanced Liberty braces")

cache = {}

def max_capacitance(cell, pin):
    key = (cell, pin)
    if key in cache:
        return cache[key]

    cm = re.search(
        r'\bcell\s*\(\s*"?'
        + re.escape(cell)
        + r'"?\s*\)\s*\{',
        liberty
    )
    if not cm:
        raise ValueError(f"Liberty cell missing: {cell}")

    body = block_after(liberty, cm)
    pm = re.search(
        r'\bpin\s*\(\s*"?'
        + re.escape(pin)
        + r'"?\s*\)\s*\{',
        body
    )
    if not pm:
        raise ValueError(f"Liberty pin missing: {cell}/{pin}")

    pin_body = block_after(body, pm)
    m = re.search(
        r'\bmax_capacitance\s*:\s*(' + num + r')\s*;',
        pin_body
    )
    cache[key] = float(m.group(1)) if m else None
    return cache[key]

begin = re.findall(r'^===== NET_BEGIN (.*?) =====$', report, re.M)
end = re.findall(r'^===== NET_END (.*?) =====$', report, re.M)

if not begin or begin != end or "NET INVENTORY COMPLETE" not in report:
    sys.exit("ERROR: Incomplete or inconsistent net inventory")

if re.search(r'^Error:|^FATAL:', report, re.M):
    sys.exit("ERROR: OpenSTA inventory contains errors")

records = re.findall(
    r'^===== NET_BEGIN (.*?) =====\n(.*?)^===== NET_END \1 =====$',
    report, re.M | re.S
)

checked = []
violations = []
unconstrained = []
external = []
unresolved = []

for net, body in records:
    cm = re.search(
        r'Total capacitance:\s*r\s*(' + num +
        r')\s*f\s*(' + num + r')',
        body
    )

    drivers = re.search(
        r'Driver pins\s*\n(.*?)(?:\nLoad pins|\Z)',
        body, re.S
    )

    if not drivers:
        unresolved.append((net, "Driver section missing"))
        continue

    cell_drivers = re.findall(
        r'^\s*(\S+)\s+output\s+'
        r'\((sky130_fd_sc_hd__\w+)\)',
        drivers.group(1), re.M
    )

    if not cell_drivers:
        external.append(net)
        continue

    if len(cell_drivers) != 1:
        unresolved.append((net, f"{len(cell_drivers)} cell drivers"))
        continue

    if cm:
        load = max(float(cm.group(1)), float(cm.group(2)))
    else:
        scalar = re.search(
            r'Total capacitance:\s*(' + num + r')',
            body
        )

        if scalar:
            load = float(scalar.group(1))
        else:
            unresolved.append((net, "Total capacitance unavailable"))
            continue

    driver, cell = cell_drivers[0]
    pin = driver.rsplit("/", 1)[-1]

    try:
        limit = max_capacitance(cell, pin)
    except ValueError as exc:
        unresolved.append((net, str(exc)))
        continue

    if limit is None:
        unconstrained.append((net, cell, pin))
        continue

    margin = limit - load

    row = (net, cell, pin, load, limit, margin)
    checked.append(row)

    if margin < -1e-9:
        violations.append(row)

print("===== DESIGN-WIDE MAX CAPACITANCE AUDIT =====")
print(f"Inventory records:        {len(records)}")
print(f"Checked cell-driven nets: {len(checked)}")
print(f"External/noncell drivers: {len(external)}")
print(f"No Liberty limit:         {len(unconstrained)}")
print(f"Unresolved records:       {len(unresolved)}")
print(f"Capacitance violations:   {len(violations)}")

print("\n===== TEN WORST CAPACITANCE MARGINS =====")
for net, cell, pin, load, limit, margin in sorted(
    checked, key=lambda x: x[5]
)[:10]:
    print(
        f"{net:20s} {cell}/{pin} "
        f"load={load:.6f}pF "
        f"limit={limit:.6f}pF "
        f"margin={margin:+.6f}pF"
    )

for title, rows in (
    ("VIOLATIONS", violations),
    ("NO LIBERTY LIMIT", unconstrained),
    ("UNRESOLVED", unresolved),
):
    if rows:
        print(f"\n===== {title} =====")
        for row in rows:
            print(*row)

if violations or unresolved:
    sys.exit(1)

print("\nAUDIT COMPLETE: All checked nets meet their Liberty limits")
