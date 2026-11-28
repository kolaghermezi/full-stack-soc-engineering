from pathlib import Path
import re

src = Path(
    "build/skid_buffer/sky130_timing_filtered_v2/"
    "skid_w128_c0.v"
)

dst = Path(
    "build/skid_buffer/sky130_fanout_repair/"
    "skid_w128_c0.v"
)

text = src.read_text()

# Locate the original enable-control gate.
driver = re.search(
    r"sky130_fd_sc_hd__and3_2\s+_172_\s*"
    r"\((.*?)\)\s*;",
    text,
    re.S
)

if not driver:
    raise SystemExit("Expected and3_2 driver not found.")

if not re.search(r"\.X\s*\(\s*_000_\s*\)", driver.group(1)):
    raise SystemExit("Driver output does not match expected net.")

# Locate every enabled flip-flop using net _000_.
pattern = re.compile(
    r"(sky130_fd_sc_hd__edfxtp_1\s+"
    r"(_\d+_)\s*\()"
    r"(.*?)"
    r"(\)\s*;)",
    re.S
)

matches = []

for m in pattern.finditer(text):
    if re.search(r"\.DE\s*\(\s*_000_\s*\)", m.group(3)):
        matches.append(m.group(2))

if len(matches) != 128:
    raise SystemExit(
        f"Expected 128 enable loads; found {len(matches)}."
    )

# Define eight branch nets.
branches = [
    f"skid_enable_branch_{i}"
    for i in range(8)
]

# Reconnect 16 flip-flops per branch.
replacements = {}

for index, name in enumerate(matches):
    replacements[name] = branches[index // 16]

def rewrite_ff(m):
    prefix, name, body, suffix = m.groups()

    if name not in replacements:
        return m.group(0)

    new_body, count = re.subn(
        r"\.DE\s*\(\s*_000_\s*\)",
        f".DE({replacements[name]})",
        body,
        count=1
    )

    if count != 1:
        raise RuntimeError(f"Failed to update {name}")

    return prefix + new_body + suffix

text = pattern.sub(rewrite_ff, text)

# Insert declarations and buffer instances before endmodule.
insert = "\n// Experimental logical enable fanout repair\n"

for net in branches:
    insert += f"wire {net};\n"

for i, net in enumerate(branches):
    insert += (
        f"sky130_fd_sc_hd__buf_4 "
        f"skid_enable_buf_{i} (\n"
        f"    .A(_000_),\n"
        f"    .X({net})\n"
        f");\n"
    )

if text.count("endmodule") != 1:
    raise SystemExit("Unexpected module structure.")

text = text.replace("endmodule", insert + "\nendmodule", 1)

dst.write_text(text)

print("Created:", dst)
print("Reconnected enable flip-flops:", len(matches))
print("Buffer branches:", len(branches))
print("Enable inputs per branch:", 16)
