from pathlib import Path
from collections import defaultdict
import os
import re

lib_text = Path(os.environ["SKY130_LIB"]).read_text()

netlist = Path(os.environ["SKID_NETLIST"]).read_text()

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




# Resolve scalar and known vector aliases.
parent = {}

def root(x):
    parent.setdefault(x, x)
    if parent[x] != x:
        parent[x] = root(parent[x])
    return parent[x]

def union(a, b):
    ra, rb = root(a), root(b)
    if ra != rb:
        parent[rb] = ra


# Extract all continuous assignments.
all_assigns = re.findall(
    r"\bassign\s+([^;]+);",
    netlist,
    re.S
)

# Parse ordinary scalar-to-scalar assignments.
identifier = (
    r"(?:\\[^\s]+|"
    r"[A-Za-z_$][\w$]*(?:\[\d+\])?)"
)

simple_assign = re.compile(
    rf"\bassign\s+({identifier})\s*=\s*"
    rf"({identifier})\s*;"
)

simple = simple_assign.findall(netlist)

for lhs, rhs in simple:
    union(lhs.strip(), rhs.strip())


# Explicitly expand the 128-bit output bus alias.
vector_assign = re.compile(
    r"\bassign\s+out_data\s*=\s*head_data\s*;"
)

output_decl = re.compile(
    r"\boutput\s+\[\s*127\s*:\s*0\s*\]"
    r"\s+out_data\s*;"
)

head_decl = re.compile(
    r"\bwire\s+\[\s*127\s*:\s*0\s*\]"
    r"\s+head_data\s*;"
)

if not vector_assign.search(netlist):
    raise SystemExit(
        "Expected output vector assignment not found"
    )

if not output_decl.search(netlist):
    raise SystemExit(
        "Expected 128-bit output declaration not found"
    )

if not head_decl.search(netlist):
    raise SystemExit(
        "Expected 128-bit head_data declaration not found"
    )

for bit in range(128):
    source = f"head_data[{bit}]"
    destination = f"out_data[{bit}]"

    if source not in drivers:
        raise SystemExit(
            f"Missing mapped-cell driver: {source}"
        )

    union(destination, source)

print("PASS: 128-bit output vector aliases resolved")

# The whole-vector assignment is handled separately.
handled_vector_assignments = 1

# Consolidate drivers and loads after alias resolution.
group_drivers = defaultdict(list)
group_loads = defaultdict(list)

for net, entries in drivers.items():
    group_drivers[root(net)].extend(entries)

for net, entries in loads.items():
    group_loads[root(net)].extend(entries)

# External output loads from the active prelayout SDC.
# This script is specific to the existing 128-bit skid-buffer SDC.
sdc = Path("constraints/skid_buffer/prelayout.sdc").read_text()


# Normalize Tcl backslash-newline continuations.
sdc_normalized = re.sub(
    r"\\\s*\n\s*",
    " ",
    sdc
)

# Extract the output load commands.
load_pattern = re.compile(
    r"set_load\s+([0-9]+(?:\.[0-9]+)?)\s+"
    r"\[get_ports\s+\{([^}]+)\}\]"
)

load_commands = load_pattern.findall(sdc_normalized)

print("===== SDC OUTPUT LOAD COMMANDS =====")

for value, ports in load_commands:
    print(f"Load: {value} pF, Ports: {ports}")

expected_loads = {
    "in_ready out_valid": 0.01,
    "out_data[*]": 0.01,
}

parsed_loads = {}

for value, ports in load_commands:
    name = " ".join(ports.split())
    if name in parsed_loads:
        raise SystemExit(f"Duplicate load command: {name}")
    parsed_loads[name] = float(value)

if parsed_loads != expected_loads:
    raise SystemExit(
        f"SDC load mismatch: {parsed_loads}"
    )

print("PASS: Output load commands verified")

output_ports = ["in_ready", "out_valid"]
output_ports += [f"out_data[{i}]" for i in range(128)]

external_loads = defaultdict(float)

for port in output_ports:
    external_loads[root(port)] += 0.01

# Fail closed if an output port cannot be associated with a cell driver.
unresolved_ports = [
    p for p in output_ports
    if not group_drivers.get(root(p))
]

if unresolved_ports:
    print("Output ports without resolved cell drivers:")
    print(unresolved_ports[:20])
    raise SystemExit(
        "Cannot complete audit: output connectivity unresolved"
    )

results = []
missing_limits = []
missing_caps = []
multiple_drivers = []

for net, driver_list in group_drivers.items():

    if len(driver_list) != 1:
        multiple_drivers.append((net, len(driver_list)))
        continue

    inst, cell, pin, info = driver_list[0]

    if info["max_cap"] is None:
        missing_limits.append((net, cell, pin))
        continue

    cmax = float(info["max_cap"])
    cload = external_loads.get(net, 0.0)

    incomplete = False

    for sinst, scell, spin, sinfo in group_loads.get(net, []):
        if sinfo["cap"] is None:
            missing_caps.append((net, scell, spin))
            incomplete = True
            break

        cload += float(sinfo["cap"])

    if incomplete:
        continue

    margin = cmax - cload
    results.append((net, inst, cell, pin, cload, cmax, margin))

results.sort(key=lambda x: x[-1])

violations = [r for r in results if r[-1] < -1e-9]

print("===== FULL NETLIST CAPACITANCE AUDIT =====")
print("Netlist:", os.environ["SKID_NETLIST"])
print("Units: pF")
print("Cells:", len(list(inst_re.finditer(netlist))))
print("Verilog assignments:", len(all_assigns))
print("Simple aliases resolved:", len(simple))
print("Driver nets evaluated:", len(results))
print("Missing driver limits:", len(missing_limits))
print("Missing sink capacitances:", len(missing_caps))
print("Multiple-driver nets:", len(multiple_drivers))
print("Capacitance violations:", len(violations))

print("\\n===== WORST 20 MARGINS =====")

for net, inst, cell, pin, cload, cmax, margin in results[:20]:
    print(
        f"{net:28s} {inst}/{pin:8s} "
        f"load={cload:.6f} "
        f"limit={cmax:.6f} "
        f"margin={margin:+.6f} pF"
    )

print("\\n===== VIOLATING NETS =====")

for net, inst, cell, pin, cload, cmax, margin in violations[:50]:
    print(
        f"{net}: {inst}/{pin} ({cell}) "
        f"load={cload:.6f} "
        f"limit={cmax:.6f} "
        f"margin={margin:+.6f} pF"
    )

# Unsupported assignments might connect additional nets.
unsupported = len(all_assigns) - len(simple)
if unsupported:
    print(
        "\\nWARNING: Unsupported assignments:",
        unsupported
    )
    print("Inspect these before accepting an audit PASS.")

if missing_limits:
    print("First missing limits:", missing_limits[:10])
if missing_caps:
    print("First missing capacitances:", missing_caps[:10])
if multiple_drivers:
    print("First multiple drivers:", multiple_drivers[:10])

if (violations or missing_limits or missing_caps
        or multiple_drivers or unsupported):
    raise SystemExit(1)

print("\\nPASS: All evaluated cell outputs meet "
      "the preliminary maximum-capacitance limits")
