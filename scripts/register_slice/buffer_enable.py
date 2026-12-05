#!/usr/bin/env python3

import json
import sys
from pathlib import Path

if len(sys.argv) != 2 or int(sys.argv[1]) not in (64, 128):
    raise SystemExit("Usage: buffer_enable.py 64|128")

width = int(sys.argv[1])
group_size = 16

src = Path(
    f"build/register_slice/c0/sky130/register_slice_w{width}.json"
)

dst = Path(
    f"build/register_slice/c0/buffered/register_slice_w{width}.json"
)

design = json.loads(src.read_text())
module = design["modules"]["register_slice"]
cells = module["cells"]

ff_type = "sky130_fd_sc_hd__edfxtp_1"
buf_type = "sky130_fd_sc_hd__buf_4"

if buf_type not in design["modules"]:
    raise SystemExit(f"Missing Liberty black-box definition: {buf_type}")

registers = sorted(
    (name, cell)
    for name, cell in cells.items()
    if cell["type"] == ff_type
)

if len(registers) != width:
    raise SystemExit(
        f"Expected {width} enabled registers; found {len(registers)}"
    )

enable_nets = {
    tuple(cell["connections"]["DE"])
    for _, cell in registers
}

if len(enable_nets) != 1:
    raise SystemExit("Expected exactly one shared enable net")

original_enable = next(iter(enable_nets))

if len(original_enable) != 1:
    raise SystemExit("Unexpected enable signal width")

original_bit = original_enable[0]

# Allocate fresh internal signal identifiers.
used_bits = []

for cell in cells.values():
    for bits in cell["connections"].values():
        used_bits.extend(b for b in bits if isinstance(b, int))

for port in module["ports"].values():
    used_bits.extend(
        b for b in port["bits"] if isinstance(b, int)
    )

for net in module.get("netnames", {}).values():
    used_bits.extend(
        b for b in net["bits"] if isinstance(b, int)
    )

next_bit = max(used_bits) + 1

for index, start in enumerate(range(0, width, group_size)):
    group = registers[start:start + group_size]

    buffer_output = next_bit
    next_bit += 1

    buffer_name = f"enable_buffer_{index}"

    cells[buffer_name] = {
        "hide_name": 0,
        "type": buf_type,
        "parameters": {},
        "attributes": {},
        "port_directions": {
            "A": "input",
            "X": "output"
        },
        "connections": {
            "A": [original_bit],
            "X": [buffer_output]
        }
    }

    module["netnames"][f"enable_buf_{index}"] = {
        "hide_name": 0,
        "bits": [buffer_output],
        "attributes": {}
    }

    for _, register in group:
        register["connections"]["DE"] = [buffer_output]

dst.write_text(json.dumps(design, indent=2))

print(f"WIDTH={width}")
print(f"BUFFERS={(width + group_size - 1) // group_size}")
print(f"LOADS_PER_BUFFER={group_size}")
print(f"OUTPUT={dst}")
