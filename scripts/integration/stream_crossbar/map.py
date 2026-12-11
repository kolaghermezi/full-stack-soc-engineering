#!/usr/bin/env python3
"""Map the registered-crossbar subsystem to Sky130 HD standard cells."""
import argparse
import collections
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import tempfile


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def quote(path):
    return '"' + str(path).replace("\\", "\\\\").replace('"', '\\"') + '"'


def main():
    root = Path(__file__).resolve().parents[3]
    default_lib = Path.home() / (
        ".ciel/ciel/sky130/versions/"
        "0fe599b2afb6708d281543108caf8310912f54af/sky130A/"
        "libs.ref/sky130_fd_sc_hd/lib/"
        "sky130_fd_sc_hd__tt_025C_1v80.lib"
    )
    parser = argparse.ArgumentParser()
    parser.add_argument("--liberty", type=Path, default=default_lib)
    args = parser.parse_args()
    lib = args.liberty.resolve()

    if not shutil.which("yosys"):
        raise SystemExit("Missing tool: yosys")
    expected_lib = (
        "8e78e14442062dba34d414fca6490b2f6b96038d4510d1438ca44fee31487135"
    )
    if not lib.is_file() or sha(lib) != expected_lib:
        raise SystemExit("Liberty differs from the reviewed TT snapshot.")

    generic_record = (
        root / "docs/integration/"
        "stream_crossbar_system_synthesis_validation.json"
    )
    generic = json.loads(generic_record.read_text())
    if not generic["all_six_generic_synthesis_passed"]:
        raise SystemExit("Passing generic synthesis matrix required.")

    simulation_record = (
        root / "docs/integration/stream_crossbar_system_validation.json"
    )
    simulation = json.loads(simulation_record.read_text())
    if not simulation["all_18_simulations_passed"]:
        raise SystemExit("Passing simulation matrix required.")

    for record in (generic, simulation):
        for name, digest in record["input_hashes"].items():
            path = root / name
            if not path.is_file() or sha(path) != digest:
                raise SystemExit("Validated input changed: " + name)

    sources = [root / name for name in (
        "rtl/common/register_slice.sv",
        "rtl/common/stream_crossbar.sv",
        "rtl/integration/stream_crossbar_system.sv",
    )]
    before = {str(path.relative_to(root)): sha(path) for path in sources}
    record_hashes = {
        str(path.relative_to(root)): sha(path)
        for path in (generic_record, simulation_record)
    }

    base = root / "reports/integration/stream_crossbar"
    base.mkdir(parents=True, exist_ok=True)
    run = Path(tempfile.mkdtemp(prefix="mapped_system_", dir=base))
    inputs = run / "inputs"
    inputs.mkdir()
    for path in sources:
        shutil.copyfile(path, inputs / path.name)

    version = subprocess.check_output(["yosys", "-V"], text=True).strip()
    (run / "tool_version.txt").write_text(version + "\n")
    dependencies = {
        "rtl": before,
        "liberty": {"path": str(lib), "sha256": expected_lib},
        "validation_records": record_hashes,
    }
    (run / "dependencies.json").write_text(
        json.dumps(dependencies, indent=2)
    )
    print("Results directory:", run, flush=True)

    geometries = [
        (2, 2, 32), (2, 3, 16), (3, 2, 32),
        (4, 4, 32), (4, 1, 8), (1, 1, 1),
    ]
    rows = []
    library = quote(lib)

    for ni, no, width in geometries:
        name = f"i{ni}_o{no}_w{width}"
        job = run / name
        job.mkdir()
        for path in sources:
            shutil.copyfile(inputs / path.name, job / path.name)

        script = (
            f"read_liberty -lib {library}\n"
            "read_verilog -sv register_slice.sv "
            "stream_crossbar.sv stream_crossbar_system.sv\n"
            f"chparam -set INPUTS {ni} -set OUTPUTS {no} "
            f"-set DATA_WIDTH {width} stream_crossbar_system\n"
            "hierarchy -check -top stream_crossbar_system\n"
            "synth -top stream_crossbar_system -flatten\n"
            "delete t:$scopeinfo\n"
            "dffunmap\n"
            f"dfflibmap -liberty {library}\n"
            f"abc -liberty {library}\n"
            "clean\n"
            "check -assert\n"
            "select -assert-none t:$*\n"
            "select -clear\n"
            f"stat -liberty {library}\n"
            "write_json mapped.json\n"
            "write_verilog -noattr mapped.v\n"
        )
        (job / "mapping.ys").write_text(script)
        command = ["yosys", "-l", "mapping.log", "mapping.ys"]
        (job / "command.json").write_text(json.dumps(command, indent=2))

        print("Mapping", name, flush=True)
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
        mapped_json = job / "mapped.json"

        if code == 0 and mapped_json.is_file():
            design = json.loads(mapped_json.read_text())
            module = design.get("modules", {}).get("stream_crossbar_system")
            if module is None:
                problems.append("Mapped top missing")
            else:
                if module.get("memories"):
                    problems.append("Memory remains")
                if module.get("processes"):
                    problems.append("Process remains")
                counts.update(
                    cell["type"]
                    for cell in module.get("cells", {}).values()
                )
                for kind in counts:
                    if not kind.startswith("sky130_fd_sc_hd__"):
                        problems.append("Unexpected cell: " + kind)
                    if "LATCH" in kind.upper() or kind.startswith(
                        ("sky130_fd_sc_hd__dlxt", "sky130_fd_sc_hd__dlrt")
                    ):
                        problems.append("Latch cell: " + kind)
        else:
            problems.append("Mapping failed or netlist missing")

        if not counts:
            problems.append("Mapped cell inventory empty")

        passed = (
            code == 0 and bool(counts) and not problems
            and (job / "mapped.v").is_file()
        )
        row = {
            "case": name,
            "parameters": {
                "INPUTS": ni, "OUTPUTS": no, "DATA_WIDTH": width,
            },
            "exit": code,
            "mapped_cells": sum(counts.values()),
            "cell_types": dict(sorted(counts.items())),
            "problems": sorted(set(problems)),
            "mapped_verilog_sha256": (
                sha(job / "mapped.v")
                if (job / "mapped.v").is_file() else None
            ),
            "mapped_json_sha256": (
                sha(mapped_json) if mapped_json.is_file() else None
            ),
            "passed": passed,
        }
        rows.append(row)
        (job / "summary.json").write_text(json.dumps(row, indent=2))
        print(json.dumps({
            key: value for key, value in row.items()
            if key != "cell_types"
        }), flush=True)

        if not passed:
            print("\n".join(
                (job / "console.log").read_text(
                    errors="replace"
                ).splitlines()[-40:]
            ))
            break

    changed = [
        name for name, digest in before.items()
        if sha(root / name) != digest
    ]
    changed += [
        name for name, digest in simulation["input_hashes"].items()
        if sha(root / name) != digest and name not in changed
    ]
    changed += [
        name for name, digest in record_hashes.items()
        if sha(root / name) != digest
    ]
    snapshot_changed = [
        path.name for path in sources
        if sha(inputs / path.name) != before[str(path.relative_to(root))]
    ]
    liberty_changed = sha(lib) != expected_lib

    complete = (
        len(rows) == 6 and all(row["passed"] for row in rows)
        and not changed and not snapshot_changed and not liberty_changed
    )
    summary = {
        "scope": "Registered stream-crossbar subsystem Sky130 HD mapping",
        "tool": version,
        "input_hashes": before,
        "liberty": dependencies["liberty"],
        "jobs": rows,
        "changed_inputs": changed,
        "changed_snapshots": snapshot_changed,
        "liberty_changed": liberty_changed,
        "all_six_mapping_jobs_passed": complete,
        "equivalence_verified": False,
        "system_timing_verified": False,
        "physical_signoff": False,
    }
    (run / "summary.json").write_text(json.dumps(summary, indent=2))

    # Local dependency index for the next equivalence runner.
    index = dict(summary)
    index["results_directory"] = str(run)
    (run / "equivalence_inputs.json").write_text(
        json.dumps(index, indent=2)
    )

    if complete:
        record = (
            root / "docs/integration/"
            "stream_crossbar_system_mapping_validation.json"
        )
        record.write_text(json.dumps(summary, indent=2) + "\n")
        local_index = base / "latest_mapping.json"
        local_index.write_text(json.dumps(index, indent=2) + "\n")
        print("Commit-ready validation record:", record)
        print("Local equivalence dependency index:", local_index)

    print("All six mapping jobs passed:", complete)
    print("Results directory:", run)
    return 0 if complete else 1


if __name__ == "__main__":
    raise SystemExit(main())
