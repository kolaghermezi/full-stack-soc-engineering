#!/usr/bin/env python3
"""Read-only design diagnostics in the user's existing OpenLane container."""
import datetime
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import zipfile

here = Path(__file__).resolve().parent
root_value = os.environ.get("FIFO_REVIEW_ROOT")
pdk_value = os.environ.get("FIFO_PDK")
if not root_value or not pdk_value:
    sys.exit("Run inside the OpenLane container with FIFO_REVIEW_ROOT and FIFO_PDK set.")
root, pdk = Path(root_value), Path(pdk_value)
if not shutil.which("openroad"):
    sys.exit("openroad is not on PATH in this shell.")
for row in json.loads((here / "input_fingerprints.json").read_text()):
    path = root / row["path"]
    if not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest() != row["sha256"]:
        sys.exit(f"Input differs from the audited snapshot; inspect before running: {path}")

jobs = []
for cell, rc in (("ss_n40C_1v60", "max"), ("ff_n40C_1v95", "min")):
    lib = pdk / f"libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__{cell}.lib"
    spef = root / f"build/fifo_async/review/rcx_ss_branched_{rc}/fifo_async_ss_branched_{rc}.spef"
    for path in (lib, spef, here / "assumptions_diagnostics.tcl"):
        if not path.is_file():
            sys.exit(f"Missing input: {path}")
    jobs.append((cell, rc, lib, spef))

stamp = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%S%fZ")
out = root / "reports/review/assumptions_audit_runs" / stamp
out.mkdir(parents=True, exist_ok=False)
metadata = {"purpose": "Additional timing-path diagnostics under the unchanged characterization model", "cases": []}
for cell, rc, lib, spef in jobs:
    case = f"assumptions_{cell}_rc_{rc}_{stamp}"
    log = out / f"{cell}_rc_{rc}.log"
    env = os.environ.copy()
    env.update(FIFO_STA_CASE=case, FIFO_STA_LIB=str(lib), FIFO_STA_SPEF=str(spef))
    print(f"Running {cell} / RC {rc}...", flush=True)
    with log.open("w") as handle:
        result = subprocess.run(["openroad", "-exit", str(here / "assumptions_diagnostics.tcl")],
                                env=env, stdout=handle, stderr=subprocess.STDOUT)
    text = log.read_text(errors="replace")
    complete = "COMPLETED: FIFO assumptions diagnostic" in text
    cap_index = text.find("===== COMMAND CAPABILITY CHECKS =====")
    regular = text[:cap_index] if cap_index >= 0 else text
    row = {"cell": cell, "rc": rc, "exit_status": result.returncode, "complete": complete,
           "liberty": str(lib), "spef": str(spef),
           "spef_sha256": hashlib.sha256(spef.read_bytes()).hexdigest(),
           "reported_timing_violation_rows": len(re.findall(r"slack \(VIOLATED\)", regular)),
           "diagnostics_before_capability_check": re.findall(r"^.*(?:WARNING|ERROR).*$", regular, re.M)}
    metadata["cases"].append(row)
    print(f"  exit={result.returncode}, diagnostic_complete={complete}, "
          f"reported timing violation rows={row['reported_timing_violation_rows']}", flush=True)
    print(f"  Log: {log}", flush=True)
    if result.returncode != 0 or not complete:
        print(text[-5000:])
        break

(out / "run_summary.json").write_text(json.dumps(metadata, indent=2) + "\n")
shutil.copy(here / "input_fingerprints.json", out / "input_fingerprints.json")
archive = out.parent / f"assumptions_results_{stamp}.zip"
with zipfile.ZipFile(archive, "x", zipfile.ZIP_DEFLATED) as bundle:
    for path in sorted(out.iterdir()):
        if path.is_file():
            bundle.write(path, path.name)
print(f"\nResults archive: {archive}")
print("Attach the results archive for path classification. A diagnostic violation count is not a CDC verdict.")
if any(row["exit_status"] != 0 or not row["complete"] for row in metadata["cases"]):
    sys.exit(1)
