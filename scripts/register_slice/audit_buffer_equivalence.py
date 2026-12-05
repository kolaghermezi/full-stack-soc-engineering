#!/usr/bin/env python3

import json
from pathlib import Path

ROOT = Path("build/register_slice/c0")

BUF = "sky130_fd_sc_hd__buf_4"

def load(width, variant):
    path = ROOT / variant / f"register_slice_w{width}.json"
    data = json.loads(path.read_text())
    return data["modules"]["register_slice"]

for width in (64, 128):
    original = load(width, "sky130")
    buffered = load(width, "buffered")

    original_cells = original["cells"]
    buffered_cells = buffered["cells"]

    buffers = {
        name: cell
        for name, cell in buffered_cells.items()
        if cell["type"] == BUF
    }

    assert len(buffers) == width // 16

    bypass = {}

    for name, cell in buffers.items():
        assert cell["port_directions"]["A"] == "input"
        assert cell["port_directions"]["X"] == "output"

        a = cell["connections"]["A"]
        x = cell["connections"]["X"]

        assert len(a) == len(x) == 1
        assert x[0] not in bypass

        bypass[x[0]] = a[0]

    # Every original cell must still exist.
    nonbuffer = {
        name: cell
        for name, cell in buffered_cells.items()
        if cell["type"] != BUF
    }

    assert set(nonbuffer) == set(original_cells), (
        "Original cell inventory changed"
    )

    # Collapse inserted buffer outputs back onto their inputs.
    for name, old_cell in original_cells.items():
        new_cell = nonbuffer[name]

        assert old_cell["type"] == new_cell["type"], (
            f"Cell type changed: {name}"
        )

        assert old_cell["parameters"] == new_cell["parameters"], (
            f"Cell parameters changed: {name}"
        )

        assert (
            old_cell["port_directions"]
            == new_cell["port_directions"]
        ), f"Cell port directions changed: {name}"

        restored = {
            pin: [bypass.get(bit, bit) for bit in bits]
            for pin, bits in new_cell["connections"].items()
        }

        assert restored == old_cell["connections"], (
            f"Unexpected connectivity difference: {name}"
        )

    # Public interfaces must remain unchanged.
    assert original["ports"] == buffered["ports"]

    # Buffer outputs must only feed the payload FF enable pins.
    for cell in nonbuffer.values():
        for pin, bits in cell["connections"].items():
            for bit in bits:
                if bit in bypass:
                    assert (
                        cell["type"]
                        == "sky130_fd_sc_hd__edfxtp_1"
                        and pin == "DE"
                    ), "Buffer output used outside the enable network"

    print(
        f"PASS WIDTH={width}: "
        f"{len(original_cells)} original cells preserved, "
        f"{len(buffers)} buffers bypassed, "
        "original connectivity restored"
    )

print("\nPASS: Structural equivalence audit complete")
