#!/usr/bin/env python3
"""Python 3.6 compatible; new timestamped report files only."""
import csv
import datetime
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import zipfile

here = Path(__file__).resolve().parent
root = Path(os.environ['FIFO_REVIEW_ROOT'])
pdk = Path(os.environ['FIFO_PDK'])
for item in json.loads((here / 'input_fingerprints.json').read_text()):
    path = root / item['path']
    if not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest() != item['sha256']:
        raise SystemExit('Input fingerprint mismatch: ' + str(path))

stamp = datetime.datetime.utcnow().strftime('%Y%m%dT%H%M%S%fZ')
folder = root / 'reports/review/payload_bounds_runs' / stamp
jobs = []
for cell in ('tt_025C_1v80', 'ss_100C_1v60', 'ss_n40C_1v60',
             'ff_100C_1v95', 'ff_n40C_1v95'):
    lib = pdk / ('libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__' + cell + '.lib')
    for rc in ('min', 'nominal', 'max'):
        spef = root / ('build/fifo_async/review/rcx_ss_branched_' + rc) / ('fifo_async_ss_branched_' + rc + '.spef')
        for path in (lib, spef, here / 'payload_bounds.tcl'):
            if not path.is_file():
                raise SystemExit('Missing input: ' + str(path))
        jobs.append((cell + '_rc_' + rc, lib, spef))
folder.mkdir(parents=True, exist_ok=False)
rows = []
summary = []
for case, lib, spef in jobs:
    env = os.environ.copy()
    env.update(FIFO_STA_CASE='payload_bounds_' + case + '_' + stamp,
               FIFO_STA_LIB=str(lib), FIFO_STA_SPEF=str(spef))
    log = folder / (case + '.log')
    print('Running ' + case + '...', flush=True)
    with log.open('w') as handle:
        result = subprocess.run(['openroad', '-exit', str(here / 'payload_bounds.tcl')],
                                env=env, stdout=handle, stderr=subprocess.STDOUT)
    text = log.read_text()
    case_rows = []
    for block in text.split('===== PAYLOAD_BIT ')[1:]:
        header = re.match(r'(\d+) CLOCK (wr_clk|rd_clk) DELAY (max|min) =====', block)
        arrival = re.search(r'^\s*([+-]?[\d.]+)\s+data arrival time', block, re.M)
        slack = re.search(r'([+-]?[\d.]+)\s+slack \(([^)]+)\)', block)
        launch = re.search(r'^\s*([+-]?[\d.]+)\s+([+-]?[\d.]+)\s+clock (?:wr_clk|rd_clk) \(rise edge\)', block, re.M)
        if not (header and arrival and slack and launch):
            continue
        case_rows.append(dict(case=case, bit=int(header[1]), clock=header[2], delay=header[3],
                              launch_edge_ns=float(launch[2]), arrival_ns=float(arrival[1]),
                              root_to_output_ns=round(float(arrival[1])-float(launch[2]), 4),
                              original_slack_ns=float(slack[1]), original_status=slack[2]))
    coverage = ('Found 0 unannotated drivers.' in text and
                'Found 0 partially unannotated drivers.' in text)
    keys = {(r['bit'], r['clock'], r['delay']) for r in case_rows}
    okay = (result.returncode == 0 and coverage and len(keys) == 128 and
            len(case_rows) == 128 and 'COMPLETED: FIFO payload per-bit reporting' in text)
    summary.append(dict(case=case, exit=result.returncode, complete=okay,
                        records=len(case_rows), coverage=coverage,
                        liberty=str(lib), spef=str(spef),
                        spef_sha256=hashlib.sha256(spef.read_bytes()).hexdigest()))
    rows.extend(case_rows)
    print('  exit={}; per-bit records={}/128; complete={}'.format(result.returncode, len(case_rows), okay), flush=True)
    if not okay:
        print(text[-3000:])
        break
with (folder / 'per_bit_paths.csv').open('w', newline='') as handle:
    if rows:
        writer = csv.DictWriter(handle, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)
(folder / 'run_summary.json').write_text(json.dumps(summary, indent=2))
(folder / 'input_fingerprints.json').write_bytes((here / 'input_fingerprints.json').read_bytes())
archive = folder.parent / ('payload_bounds_results_' + stamp + '.zip')
with zipfile.ZipFile(str(archive), 'w', zipfile.ZIP_DEFLATED) as out:
    for path in sorted(folder.iterdir()):
        out.write(str(path), path.name)
print('Results archive: ' + str(archive))
print('Original cross-clock slack is retained for traceability, not used as a protocol verdict.')
if len(summary) != 15 or not all(item['complete'] for item in summary):
    raise SystemExit(1)
