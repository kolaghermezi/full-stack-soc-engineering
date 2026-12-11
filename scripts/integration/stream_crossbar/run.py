#!/usr/bin/env python3
"""Run registered-crossbar simulations; retain plain files, not archives."""
import argparse
import hashlib
import itertools
import json
import os
from pathlib import Path
import shlex
import shutil
import subprocess
import tempfile


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--root", type=Path,
        default=Path(__file__).resolve().parents[3],
    )
    args = parser.parse_args()
    root = args.root.resolve()
    compiler = os.environ.get("IVERILOG", "iverilog")
    runtime = os.environ.get("VVP", "vvp")
    flags = shlex.split(os.environ.get("IVERILOG_FLAGS", ""))

    for tool in (compiler, runtime):
        if not shutil.which(tool):
            raise SystemExit("Missing tool: " + tool)

    sources = [root / name for name in (
        "rtl/common/register_slice.sv",
        "rtl/common/stream_crossbar.sv",
        "rtl/integration/stream_crossbar_system.sv",
        "tb/integration/tb_stream_crossbar_system.sv",
    )]
    for path in sources:
        if not path.is_file():
            raise SystemExit("Missing input: " + str(path))

    before = {str(p.relative_to(root)): sha(p) for p in sources}
    base = root / "reports/integration/stream_crossbar"
    base.mkdir(parents=True, exist_ok=True)
    run = Path(tempfile.mkdtemp(prefix="registered_system_", dir=base))
    snapshot = run / "inputs"
    snapshot.mkdir()
    for path in sources:
        shutil.copyfile(path, snapshot / path.name)

    (run / "input_hashes.json").write_text(json.dumps(before, indent=2))
    version = subprocess.run(
        [compiler, *flags, "-V"], capture_output=True, text=True,
    )
    (run / "tool_version.txt").write_text(version.stdout + version.stderr)
    print("Results directory:", run, flush=True)

    def execute(command, job, stage):
        (job / (stage + "_command.json")).write_text(
            json.dumps(command, indent=2)
        )
        with (job / (stage + ".log")).open("w") as handle:
            try:
                return subprocess.run(
                    command, stdout=handle, stderr=subprocess.STDOUT,
                    timeout=60,
                ).returncode
            except subprocess.TimeoutExpired:
                handle.write("\nRUNNER TIMEOUT\n")
                return 124

    rows = []
    geometries = [
        (2, 2, 32), (2, 3, 16), (3, 2, 32),
        (4, 4, 32), (4, 1, 8), (1, 1, 1),
    ]

    for (ni, no, width), seed in itertools.product(
        geometries, (1, 42, 12345)
    ):
        name = f"i{ni}_o{no}_w{width}_s{seed}"
        job = run / name
        job.mkdir()
        executable = job / "test.vvp"
        command = [
            compiler, *flags, "-g2012", "-Wall",
            "-s", "tb_stream_crossbar_system", "-o", str(executable),
        ]
        for key, value in (
            ("INPUTS", ni), ("OUTPUTS", no),
            ("DATA_WIDTH", width), ("SEED", seed),
        ):
            command.append(f"-Ptb_stream_crossbar_system.{key}={value}")
        command += [str(snapshot / p.name) for p in sources]

        compile_exit = execute(command, job, "compile")
        simulation_exit, output = None, ""
        if compile_exit == 0:
            simulation_exit = execute(
                [runtime, str(executable)], job, "simulation"
            )
            output = (job / "simulation.log").read_text(errors="replace")

        passed = (
            compile_exit == 0 and simulation_exit == 0
            and output.count("PASS system inputs=") == 1
            and "FATAL:" not in output and "ERROR:" not in output
        )
        row = dict(
            case=name, compile_exit=compile_exit,
            simulation_exit=simulation_exit, passed=passed,
        )
        rows.append(row)
        print(json.dumps(row), flush=True)
        if not passed:
            log = job / (
                "simulation.log" if compile_exit == 0 else "compile.log"
            )
            print(log.read_text(errors="replace")[-6000:])
            break

    changed = [
        name for name, digest in before.items()
        if sha(root / name) != digest
    ]
    snapshot_changed = [
        p.name for p in sources
        if sha(snapshot / p.name) != before[str(p.relative_to(root))]
    ]
    complete = (
        len(rows) == 18 and all(r["passed"] for r in rows)
        and not changed and not snapshot_changed
    )
    summary = dict(
        jobs=rows,
        changed_inputs=changed,
        changed_snapshots=snapshot_changed,
        all_18_simulations_passed=complete,
        scope="Registered stream-crossbar reference subsystem",
        formal_system_proof=False,
        system_synthesis_verified=False,
        system_timing_verified=False,
        full_soc_acceptance=False,
        physical_signoff=False,
    )
    (run / "summary.json").write_text(json.dumps(summary, indent=2))

    if complete:
        validation = (
            root / "docs/integration/stream_crossbar_system_validation.json"
        )
        validation.parent.mkdir(parents=True, exist_ok=True)
        validation.write_text(json.dumps({
            "scope": summary["scope"],
            "tool": version.stdout.splitlines()[0],
            "input_hashes": before,
            "jobs": rows,
            "all_18_simulations_passed": True,
            "formal_system_proof": False,
            "system_synthesis_verified": False,
            "system_timing_verified": False,
            "full_soc_acceptance": False,
            "physical_signoff": False,
        }, indent=2) + "\n")
        print("Commit-ready validation record:", validation)

    print("All 18 subsystem simulations passed:", complete)
    print("Results directory:", run)
    return 0 if complete else 1


if __name__ == "__main__":
    raise SystemExit(main())
