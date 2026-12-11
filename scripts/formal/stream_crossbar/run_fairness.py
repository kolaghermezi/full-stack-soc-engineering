#!/usr/bin/env python3
import hashlib
import json
import shutil
import subprocess
import tempfile
import zipfile
from pathlib import Path

root = Path(__file__).resolve().parents[3]
rtl = root / "rtl/common/stream_crossbar.sv"
harness = root / "formal/stream_crossbar/stream_crossbar_fairness_formal.sv"

expected = {
    rtl: "aa1954288655564889529736f4097541891eae14d7c674890424f90291079af1",
    harness: "0614abeb64a2edcef9a7b7be5f34327b563a35432baee3571807ae1467f1cbca",
}

def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

for tool in ("yosys", "sby", "z3"):
    if not shutil.which(tool):
        raise SystemExit("Missing tool: " + tool)

for p, digest in expected.items():
    if not p.is_file() or sha(p) != digest:
        raise SystemExit("Missing or changed input: " + str(p))

sources = [rtl, harness, Path(__file__).resolve()]
before = {str(p.relative_to(root)): sha(p) for p in sources}
base = root / "reports/formal/stream_crossbar"
base.mkdir(parents=True, exist_ok=True)
retained = base / "fairness_pdr_undef_i7r8ka2k"
prior = json.loads((retained / "summary.json").read_text())
if not prior["passed"] or prior["assertion_cells"] != 4:
    raise SystemExit("Expected retained PDR PASS missing.")
if (retained / "work/status").read_text().split()[0] != "PASS":
    raise SystemExit("Retained status is not PASS.")
for p in (rtl, harness):
    if sha(p) != sha(retained / "inputs" / p.name):
        raise SystemExit("Retained source mismatch: " + str(p))
run = Path(tempfile.mkdtemp(prefix="fairness_", dir=str(base)))
snapshot = run / "inputs"
snapshot.mkdir()

for p in sources:
    shutil.copyfile(p, snapshot / p.name)
(run / "input_hashes.json").write_text(json.dumps(before, indent=2))

for tool, arguments in (
    ("yosys", ["-V"]), ("z3", ["--version"]), ("sby", ["--version"]),
):
    result = subprocess.run(
        [tool] + arguments, stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT, text=True,
    )
    (run / (tool + "_version.log")).write_text(result.stdout)

print("Results directory:", run, flush=True)
rows = [dict(task="prove_i2_o2_w32", exit=0, status=prior["status"],
             assertion_cells=4, cover_traces=0, passed=True,
             retained_from=str(retained))]
stop = False

try:
    for ni, no, width in [
        (2, 2, 32), (2, 3, 16), (3, 2, 32),
        (4, 4, 32), (4, 1, 8), (1, 1, 1),
    ]:
        for mode in ("prove", "cover"):
            if (ni, no, width, mode) == (2, 2, 32, "prove"):
                continue
            name = f"{mode}_i{ni}_o{no}_w{width}"
            job = run / name
            job.mkdir()
            depth = max(20, 2 * ni + 4) if mode == "cover" else 2 * ni + 4

            engine = "abc pdr" if mode == "prove" else "smtbmc --unroll z3"
            mapping = (
                "techmap\nopt -fast\nsetundef -anyseq\nopt_clean\n"
                if mode == "prove" else ""
            )
            config = job / "job.sby"
            config.write_text(
                f"[options]\nmode {mode}\ndepth {depth}\ntimeout 120\n\n"
                f"[engines]\n{engine}\n\n"
                "[script]\n"
                "read -formal stream_crossbar.sv stream_crossbar_fairness_formal.sv\n"
                f"chparam -set INPUTS {ni} -set OUTPUTS {no} "
                f"-set DATA_WIDTH {width} stream_crossbar_fairness_formal\n"
                "prep -top stream_crossbar_fairness_formal -flatten\n"
                "async2sync\n"
                "chformal -assert -lower\n"
                "opt_clean\n"
                f"{mapping}"
                "write_json ../prepared.json\n\n"
                "[files]\n"
                + str(snapshot / rtl.name) + "\n"
                + str(snapshot / harness.name) + "\n"
            )

            print("Running", name, flush=True)
            log = job / "console.log"
            with log.open("w") as handle:
                code = subprocess.run(
                    ["sby", "-d", str(job / "work"), str(config)],
                    stdout=handle, stderr=subprocess.STDOUT,
                ).returncode

            status_file = job / "work/status"
            status = (
                status_file.read_text().strip()
                if status_file.exists() else "MISSING"
            )
            assertions = 0
            inventory = job / "work/prepared.json"
            if inventory.exists():
                design = json.loads(inventory.read_text())
                assertions = sum(
                    c["type"] == "$assert"
                    for m in design["modules"].values()
                    for c in m.get("cells", {}).values()
                )

            traces = len(list((job / "work").glob("engine_*/trace*.vcd")))
            passed = (
                code == 0 and status.split()[0] == "PASS"
                and assertions > 0
                and (mode != "cover" or traces > 0)
            )
            row = dict(
                task=name, exit=code, status=status,
                assertion_cells=assertions,
                cover_traces=traces, passed=passed,
            )
            rows.append(row)
            print(json.dumps(row), flush=True)

            if not passed:
                print("\n".join(
                    log.read_text(errors="replace").splitlines()[-25:]
                ))
                stop = True
                break
        if stop:
            break
except Exception as error:
    rows.append(dict(task="runner", passed=False, error=str(error)))
finally:
    changed = [
        str(p.relative_to(root)) for p in sources
        if not p.is_file() or sha(p) != before[str(p.relative_to(root))]
    ]
    complete = (
        len(rows) == 12 and all(r["passed"] for r in rows) and not changed
    )
    (run / "summary.json").write_text(json.dumps({
        "jobs": rows,
        "changed_inputs": changed,
        "all_12_fairness_cover_jobs_passed": complete,
        "fairness_unit": "accepted destination-output transfers",
        "unconditional_cycle_liveness": False,
        "timing_signoff": False,
    }, indent=2))

    archive = base / (run.name + ".zip")
    with zipfile.ZipFile(archive, "x", zipfile.ZIP_DEFLATED) as output:
        for folder in (retained, run):
            for p in sorted(folder.rglob("*")):
                if p.is_file():
                    output.write(p, str(p.relative_to(base)))

    print("Changed inputs:", len(changed))
    print("Complete fairness/cover matrix passed:", complete)
    print("Results archive:", archive)

raise SystemExit(0 if complete else 1)
