from pathlib import Path
import re

src = Path(
    "build/skid_buffer/sky130_fanout_repair/"
    "skid_w128_c0.v"
)

dst = Path(
    "build/skid_buffer/sky130_fanout_repair_v2/"
    "skid_w128_c0.v"
)

text = src.read_text()

# Confirm first repair exists.
assert text.count("sky130_fd_sc_hd__buf_4 skid_enable_buf_") == 8, \
    "First repair's eight buffers not found"

# Confirm second driver.
driver = re.search(
    r"sky130_fd_sc_hd__inv_1\s+_171_\s*"
    r"\((.*?)\)\s*;",
    text,
    re.S
)

if not driver:
    raise SystemExit("Expected _171_ inverter not found")

if not re.search(r"\.Y\s*\(\s*_001_\s*\)", driver.group(1)):
    raise SystemExit("Second driver output mismatch")

# Find second bank of enable flip-flops.
pattern = re.compile(
    r"(sky130_fd_sc_hd__edfxtp_1\s+"
    r"(_\d+_)\s*\()"
    r"(.*?)"
    r"(\)\s*;)",
    re.S
)

targets = []

for m in pattern.finditer(text):
    if re.search(r"\.DE\s*\(\s*_001_\s*\)", m.group(3)):
        targets.append(m.group(2))

if len(targets) != 128:
    raise SystemExit(
        f"Expected 128 second-bank loads; found {len(targets)}"
    )

branches = [
    f"skid_enable_second_branch_{i}"
    for i in range(8)
]

replacements = {
    name: branches[i // 16]
    for i, name in enumerate(targets)
}

def rewrite(m):
    prefix, name, body, suffix = m.groups()

    if name not in replacements:
        return m.group(0)

    body, count = re.subn(
        r"\.DE\s*\(\s*_001_\s*\)",
        f".DE({replacements[name]})",
        body,
        count=1
    )

    if count != 1:
        raise RuntimeError(f"Failed to update {name}")

    return prefix + body + suffix

text = pattern.sub(rewrite, text)

# Add eight general-purpose buffer instances.
insert = "\n// Second-bank logical enable fanout repair\n"

for net in branches:
    insert += f"wire {net};\n"

for i, net in enumerate(branches):
    insert += (
        f"sky130_fd_sc_hd__buf_4 "
        f"skid_enable_second_buf_{i} (\n"
        f"    .A(_001_),\n"
        f"    .X({net})\n"
        f");\n"
    )

if text.count("endmodule") != 1:
    raise SystemExit("Unexpected module structure")

text = text.replace(
    "endmodule",
    insert + "\nendmodule",
    1
)

dst.write_text(text)

print("Created:", dst)
print("First-bank buffers preserved: 8")
print("Second-bank buffers inserted: 8")
print("Second-bank DE inputs reconnected:", len(targets))
print("Total repair buffers: 16")
