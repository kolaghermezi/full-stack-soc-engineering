#!/usr/bin/env python3
"""Python 3.6 compatible. New report directories only; no implementation writes."""
import csv
import datetime
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import zipfile

here = Path(__file__).resolve().parent
root = Path(os.environ['FIFO_REVIEW_ROOT']).resolve()
pdk = Path(os.environ['FIFO_PDK']).resolve()
if not shutil.which('openroad'):
    raise SystemExit('Run inside the OpenLane container with openroad available.')
manifest = json.loads((here / 'input_fingerprints.json').read_text())
for item in manifest:
    path = root / item['path']
    if not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest() != item['sha256']:
        raise SystemExit('Input fingerprint mismatch: ' + str(path))
odb = root / 'build/fifo_async/review/detailed_route_ss_branched/fifo_async_detailed_route_ss_branched.odb'
if not odb.is_file():
    raise SystemExit('Missing routed database: ' + str(odb))
jobs = []
for cell in ('tt_025C_1v80', 'ss_100C_1v60', 'ss_n40C_1v60',
             'ff_100C_1v95', 'ff_n40C_1v95'):
    lib = pdk / ('libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__' + cell + '.lib')
    for rc in ('min', 'nominal', 'max'):
        spef = root / ('build/fifo_async/review/rcx_ss_branched_' + rc) / ('fifo_async_ss_branched_' + rc + '.spef')
        for path in (lib, spef):
            if not path.is_file():
                raise SystemExit('Missing input: ' + str(path))
        jobs.append((cell + '_rc_' + rc, lib, spef))
stamp = datetime.datetime.utcnow().strftime('%Y%m%dT%H%M%S%fZ')
folder = root / 'reports/review/physical_cdc_runs' / stamp
folder.mkdir(parents=True, exist_ok=False)
tracked = [root / item['path'] for item in manifest] + [odb]
tracked += list(here.glob('*.tcl')) + list(here.glob('*.py'))
tracked += list({p for _, lib, spef in jobs for p in (lib, spef)})
tracked = sorted(set(tracked))
hashes = {str(p): hashlib.sha256(p.read_bytes()).hexdigest() for p in tracked}
(folder / 'input_hashes.json').write_text(json.dumps(hashes, indent=2))
for name in ('physical_review.tcl', 'run.py', 'input_fingerprints.json',
             'INTEGRATION_CONTRACT.md', 'integration_requirements.json'):
    (folder / name).write_bytes((here / name).read_bytes())
rows, summary = [], []
number = r'[+-]?(?:\d+(?:\.\d*)?|\.\d+)'
print('Case | crossing records/10 | interstage records/20 | complete', flush=True)
for case, lib, spef in jobs:
    env = os.environ.copy()
    env.update(FIFO_STA_CASE='physical_cdc_' + case + '_' + stamp,
               FIFO_STA_LIB=str(lib), FIFO_STA_SPEF=str(spef))
    log = folder / (case + '.log')
    with log.open('w') as handle:
        result = subprocess.run(['openroad', '-exit', str(here / 'physical_review.tcl')],
                                env=env, stdout=handle, stderr=subprocess.STDOUT)
    text = log.read_text()
    case_rows = []
    parts = re.split(r'===== CDC_(CROSS|INTERSTAGE) (\d+) (max|min) =====', text)
    for i in range(1, len(parts), 4):
        kind, index, delay, body = parts[i:i+4]
        slack = re.search(r'(' + number + r')\s+slack \(([^)]+)\)', body)
        arrival = re.search(r'^\s*(' + number + r')\s+data arrival time', body, re.M)
        launch = re.search(r'^\s*(' + number + r')\s+(' + number + r')\s+clock (wr_clk|rd_clk) \(rise edge\)', body, re.M)
        endpoint = re.search(r'^Endpoint:\s*(\S+)', body, re.M)
        startpoint = re.search(r'^Startpoint:\s*(\S+)', body, re.M)
        clock_pin = None
        if startpoint:
            clock_pin = re.search(r'^\s*(' + number + r')\s+(' + number +
                r')\s+[^\n]*' + re.escape(startpoint[1] + '/CLK') + r'\s', body, re.M)
        if not (slack and arrival and clock_pin and endpoint):
            continue
        case_rows.append(dict(case=case, kind=kind, chain=int(index), delay=delay,
            launch_clock=(launch[3] if launch else ('wr_clk' if int(index) < 5 else 'rd_clk')),
            launch_edge_ns=(float(launch[2]) if launch else ''),
            arrival_ns=float(arrival[1]),
            reference=('source_clock_pin' if kind == 'CROSS' else 'source_clock_root'),
            clock_pin_to_endpoint_ns=round(float(arrival[1])-float(clock_pin[2]), 6),
            root_to_endpoint_ns=(round(float(arrival[1])-float(launch[2]), 6)
                                 if launch and kind != 'CROSS' else ''),
            reported_slack_ns=float(slack[1]), status=slack[2], endpoint=endpoint[1]))
    crosses = sum(r['kind'] == 'CROSS' for r in case_rows)
    inter = sum(r['kind'] == 'INTERSTAGE' for r in case_rows)
    keys = {(r['kind'], r['chain'], r['delay']) for r in case_rows}
    coverage = ('Found 0 unannotated drivers.' in text and
                'Found 0 partially unannotated drivers.' in text)
    complete = (result.returncode == 0 and crosses == 10 and inter == 20 and
                len(keys) == 30 and coverage and
                'COMPLETED: FIFO physical CDC read-only survey' in text)
    summary.append(dict(case=case, exit=result.returncode, complete=complete,
                        crossing_records=crosses, interstage_records=inter,
                        coverage=coverage))
    rows.extend(case_rows)
    print('{} | {} | {} | {}'.format(case, crosses, inter, complete), flush=True)
    # A text search is an inventory, not evidence of qualified MTBF constants.
    lib_text = lib.read_text(errors='replace')
    hits = re.findall(r'(?im)^.*\b(?:metastability|metastable|mtbf|tau)\b.*$', lib_text)
    (folder / (case + '_reliability_terms.json')).write_text(json.dumps(hits[:30], indent=2))
    if not complete:
        print(text[-4000:])
        break
if rows:
    with (folder / 'timing_paths.csv').open('w', newline='') as handle:
        writer = csv.DictWriter(handle, fieldnames=list(rows[0]))
        writer.writeheader(); writer.writerows(rows)
changed = [str(p) for p in tracked if hashlib.sha256(p.read_bytes()).hexdigest() != hashes[str(p)]]
(folder / 'run_summary.json').write_text(json.dumps(dict(cases=summary, changed_inputs=changed), indent=2))
archive = folder.parent / ('physical_cdc_results_' + stamp + '.zip')
with zipfile.ZipFile(str(archive), 'x', zipfile.ZIP_DEFLATED) as out:
    for path in sorted(folder.iterdir()):
        out.write(str(path), path.name)
print('Results archive:', archive)
print('Changed tracked inputs:', len(changed))
print('Crossing minimum delays are not measured: existing cross-clock hold exceptions are retained.')
print('Report completeness is not a CDC, MTBF, or receiver timing acceptance verdict.')
if changed or len(summary) != 15 or not all(s['complete'] for s in summary):
    raise SystemExit(1)
