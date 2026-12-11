#!/usr/bin/env python3
"""Generic synthesis matrix for the registered crossbar subsystem."""
import collections
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import tempfile


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    root = Path(__file__).resolve().parents[3]
    if not shutil.which("yosys"):
        raise SystemExit("Missing tool: yosys")

    simulation_record = (
        root / "docs/integration/stream_crossbar_system_validation.json"
    )
    prior = json.loads(simulation_record.read_text())
    if not prior["all_18_simulations_passed"]:
        raise SystemExit("Passing subsystem simulation matrix required.")

    # Check every input covered by the retained simulation result.
    for name, digest in prior["input_hashes"].items():
        path = root / name
        if not path.is_file() or sha(path) != digest:
            raise SystemExit("Simulation input changed: " + name)

    sources = [root / name for name in (
        "rtl/common/register_slice.sv",
        "rtl/common/stream_crossbar.sv",
        "rtl/integration/stream_crossbar_system.sv",
    )]
    before = {str(p.relative_to(root)): sha(p) for p in sources}

    base = root / "reports/integration/stream_crossbar"
    base.mkdir(parents=True, exist_ok=True)
    run = Path(tempfile.mkdtemp(prefix="generic_system_", dir=base))
    inputs = run / "inputs"
    inputs.mkdir()
    for path in sources:
        shutil.copyfile(path, inputs / path.name)
    (run / "input_hashes.json").write_text(json.dumps(before, indent=2))

    version = subprocess.check_output(["yosys", "-V"], text=True).strip()
    (run / "tool_version.txt").write_text(version + "\n")
    print("Results directory:", run, flush=True)

    geometries = [
        (2, 2, 32), (2, 3, 16), (3, 2, 32),
        (4, 4, 32), (4, 1, 8), (1, 1, 1),
    ]
    rows = []

    for ni, no, width in geometries:
        name = f"i{ni}_o{no}_w{width}"
        job = run / name
        job.mkdir()
        for path in sources:
            shutil.copyfile(inputs / path.name, job / path.name)

        script = (
            "read_verilog -sv register_slice.sv "
            "stream_crossbar.sv stream_crossbar_system.sv\n"
            f"chparam -set INPUTS {ni} -set OUTPUTS {no} "
            f"-set DATA_WIDTH {width} stream_crossbar_system\n"
            "hierarchy -check -top stream_crossbar_system\n"
            "synth -top stream_crossbar_system -flatten\n"
            "delete t:$scopeinfo\n"
            "check -assert\n"
            "stat\n"
            "write_json netlist.json\n"
            "write_verilog -noattr netlist.v\n"
        )
        (job / "synth.ys").write_text(script)
        print("Synthesizing", name, flush=True)

        command = ["yosys", "-l", "synthesis.log", "synth.ys"]
        (job / "command.json").write_text(json.dumps(command, indent=2))
        with (job / "console.log").open("w") as handle:
            try:
                code = subprocess.run(
                    command, cwd=job, stdout=handle,
                    stderr=subprocess.STDOUT, timeout=180,
                ).returncode
            except subprocess.TimeoutExpired:
                handle.write("\nRUNNER TIMEOUT\n")
                code = 124

        counts = collections.Counter()
        problems = []
        netlist = job / "netlist.json"

        if code == 0 and netlist.is_file():
            design = json.loads(netlist.read_text())
            modules = design.get("modules", {})
            if set(modules) != {"stream_crossbar_system"}:
                problems.append("Unexpected remaining hierarchy")
            for module in modules.values():
                if module.get("memories"):
                    problems.append("Unmapped memory remains")
                if module.get("processes"):
                    problems.append("Unlowered process remains")
                for cell in module.get("cells", {}).values():
                    kind = cell["type"]
                    counts[kind] += 1
                    if "LATCH" in kind.upper():
                        problems.append("Latch remains: " + kind)
                    if "MEM" in kind.upper():
                        problems.append("Memory cell remains: " + kind)
                    if not kind.startswith("$_"):
                        problems.append("Unexpected generic cell: " + kind)
        else:
            problems.append("Synthesis failed or netlist missing")

        flops = sum(
            count for kind, count in counts.items()
            if "DFF" in kind.upper()
        )
        if not counts or flops == 0:
            problems.append("Expected sequential implementation missing")

        row = {
            "case": name,
            "exit": code,
            "total_cells": sum(counts.values()),
            "flipflop_cells": flops,
            "cell_types": dict(sorted(counts.items())),
            "problems": sorted(set(problems)),
            "netlist_sha256": (
                sha(job / "netlist.v")
                if (job / "netlist.v").is_file() else None
            ),
            "passed": code == 0 and bool(counts) and not problems,
        }
        rows.append(row)
        (job / "summary.json").write_text(json.dumps(row, indent=2))
        print(json.dumps({
            k: v for k, v in row.items() if k != "cell_types"
        }), flush=True)

        if not row["passed"]:
            print("\n".join(
                (job / "console.log").read_text(
                    errors="replace"
                ).splitlines()[-40:]
            ))
            break

    changed = [
        name for name, digest in prior["input_hashes"].items()
        if sha(root / name) != digest
    ]
    snapshot_changed = [
        path.name for path in sources
        if sha(inputs / path.name) != before[str(path.relative_to(root))]
    ]
    complete = (
        len(rows) == len(geometries)
        and all(row["passed"] for row in rows)
        and not changed and not snapshot_changed
    )
    summary = {
        "scope": "Registered stream-crossbar subsystem generic synthesis",
        "tool": version,
        "input_hashes": before,
        "jobs": rows,
        "changed_inputs": changed,
        "changed_snapshots": snapshot_changed,
        "all_six_generic_synthesis_passed": complete,
        "mapped_synthesis_verified": False,
        "equivalence_verified": False,
        "system_timing_verified": False,
        "physical_signoff": False,
    }
    (run / "summary.json").write_text(json.dumps(summary, indent=2))

    if complete:
        record = (
            root / "docs/integration/"
            "stream_crossbar_system_synthesis_validation.json"
        )
        record.write_text(json.dumps(summary, indent=2) + "\n")
        print("Commit-ready validation record:", record)

    print("All six generic synthesis jobs passed:", complete)
    print("Results directory:", run)
    return 0 if complete else 1


if __name__ == "__main__":
    raise SystemExit(main())
