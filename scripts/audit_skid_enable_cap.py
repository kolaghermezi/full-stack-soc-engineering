from pathlib import Path
from collections import defaultdict
import os
import re

lib_text = Path(os.environ["SKY130_LIB"]).read_text()

netlist = Path(
    "build/skid_buffer/sky130_fanout_repair_v2/"
    "skid_w128_c0.v"
).read_text()

# Extract a brace-delimited Liberty block.
def block_at(text, open_pos):
    if text[open_pos] != "{":
        raise ValueError("Expected opening brace")

    depth = 0
    quoted = False
    escaped = False

    for i in range(open_pos, len(text)):
        ch = text[i]

        if quoted:
            if escaped:
                escaped = False
            elif ch == "\\":
                escaped = True
            elif ch == '"':
                quoted = False
            continue

        if ch == '"':
            quoted = True
        elif ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1

            if depth == 0:
                return text[open_pos + 1:i]

    raise ValueError("Unbalanced Liberty braces")


def attribute(body, name):
    m = re.search(
        rf"(?m)^\s*{re.escape(name)}\s*:\s*([^;]+);",
        body
    )
    return m.group(1).strip().strip('"') if m else None


# Parse the Liberty cells and their pin blocks.
cells = {}

cell_re = re.compile(
    r'\bcell\s*\(\s*"?([^")]+)"?\s*\)\s*\{'
)

pin_re = re.compile(
    r'\bpin\s*\(\s*"?([^")]+)"?\s*\)\s*\{'
)

for cm in cell_re.finditer(lib_text):
    cell_name = cm.group(1).strip()
    body = block_at(lib_text, cm.end() - 1)

    pins = {}

    for pm in pin_re.finditer(body):
        name = pm.group(1).strip()
        pin_body = block_at(body, pm.end() - 1)

        pins[name] = {
            "direction": attribute(pin_body, "direction"),
            "cap": attribute(pin_body, "capacitance"),
            "max_cap": attribute(
                pin_body, "max_capacitance"
            ),
        }

    cells[cell_name] = pins


# Parse mapped Verilog cell instances.
inst_re = re.compile(
    r'(sky130_fd_sc_hd__\w+)\s+'
    r'(\\?\S+)\s*\((.*?)\)\s*;',
    re.S
)

connection_re = re.compile(
    r'\.(\w+)\s*\(\s*([^)]+?)\s*\)'
)

drivers = defaultdict(list)
loads = defaultdict(list)

for im in inst_re.finditer(netlist):
    cell_type, inst_name, body = im.groups()

    if cell_type not in cells:
        raise RuntimeError(
            f"Missing Liberty cell: {cell_type}"
        )

    for pin, net in connection_re.findall(body):
        net = net.strip()
        pin_info = cells[cell_type].get(pin)

        if pin_info is None:
            raise RuntimeError(
                f"Missing Liberty pin: {cell_type}/{pin}"
            )

        entry = (inst_name, cell_type, pin, pin_info)

        if pin_info["direction"] == "output":
            drivers[net].append(entry)

        elif pin_info["direction"] == "input":
            loads[net].append(entry)


# Audit the two root nets plus all 16 branches.
targets = ["_000_", "_001_"]

targets += [
    f"skid_enable_branch_{i}"
    for i in range(8)
]

targets += [
    f"skid_enable_second_branch_{i}"
    for i in range(8)
]

violations = 0

print("===== ENABLE NETWORK CAPACITANCE AUDIT =====")
print("Units: pF\n")

for net in targets:
    drv = drivers.get(net, [])
    sinks = loads.get(net, [])

    if len(drv) != 1:
        raise RuntimeError(
            f"{net}: expected one driver, got {len(drv)}"
        )

    if not sinks:
        raise RuntimeError(
            f"{net}: no sink pins found"
        )

    name, cell, pin, info = drv[0]

    if info["max_cap"] is None:
        raise RuntimeError(
            f"{net}: driver has no max_capacitance"
        )

    cmax = float(info["max_cap"])
    cload = 0.0

    for sname, scell, spin, sinfo in sinks:
        if sinfo["cap"] is None:
            raise RuntimeError(
                f"Missing input capacitance: "
                f"{scell}/{spin}"
            )

        cload += float(sinfo["cap"])

    margin = cmax - cload

    status = "PASS" if margin >= -1e-9 else "FAIL"

    if status == "FAIL":
        violations += 1

    print(f"Net: {net}")
    print(f"  Driver: {name}/{pin} ({cell})")
    print(f"  Loads: {len(sinks)}")
    print(f"  Cload: {cload:.6f} pF")
    print(f"  Cmax:  {cmax:.6f} pF")
    print(f"  Margin: {margin:+.6f} pF")
    print(f"  Result: {status}\n")

print("===== SUMMARY =====")
print("Nets checked:", len(targets))
print("Capacitance violations:", violations)

if violations:
    raise SystemExit(1)

print("PASS: All targeted enable nets meet "
      "their preliminary capacitance limits")
