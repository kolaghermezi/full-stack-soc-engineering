#!/usr/bin/env python3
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
manifest = json.loads((here / 'input_fingerprints.json').read_text())
for item in manifest:
    p = root / item['path']
    if not p.is_file() or hashlib.sha256(p.read_bytes()).hexdigest() != item['sha256']:
        raise SystemExit('Input fingerprint mismatch: ' + str(p))
odb = root / 'build/fifo_async/review/detailed_route_ss_branched/fifo_async_detailed_route_ss_branched.odb'
jobs = []
for cell in ('tt_025C_1v80', 'ss_100C_1v60', 'ss_n40C_1v60', 'ff_100C_1v95', 'ff_n40C_1v95'):
    lib = pdk / ('libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__' + cell + '.lib')
    for rc in ('min', 'nominal', 'max'):
        spef = root / ('build/fifo_async/review/rcx_ss_branched_' + rc) / ('fifo_async_ss_branched_' + rc + '.spef')
        for p in (lib, spef, odb):
            if not p.is_file(): raise SystemExit('Missing input: ' + str(p))
        jobs.append((cell + '_rc_' + rc, lib, spef))
tracked = {root / item['path'] for item in manifest}
tracked.add(odb)
tracked.update(p for _, lib, spef in jobs for p in (lib, spef))
hashes = {str(p): hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(tracked)}
stamp = datetime.datetime.utcnow().strftime('%Y%m%dT%H%M%S%fZ')
folder = root / 'reports/review/clock_insertion_runs' / stamp
folder.mkdir(parents=True, exist_ok=False)
(folder / 'input_hashes.json').write_text(json.dumps(hashes, indent=2))
for name in ('run.py', 'clock_pins.tcl', 'input_fingerprints.json'):
    (folder / name).write_bytes((here / name).read_bytes())
summary = []
print('Case | clock-pin sections/60 | process completed', flush=True)
for case, lib, spef in jobs:
    env = os.environ.copy()
    env.update(FIFO_STA_CASE='clock_insert_' + case + '_' + stamp,
               FIFO_STA_LIB=str(lib), FIFO_STA_SPEF=str(spef))
    log = folder / (case + '.log')
    with log.open('w') as handle:
        result = subprocess.run(['openroad', '-exit', str(here / 'clock_pins.tcl')],
                                env=env, stdout=handle, stderr=subprocess.STDOUT)
    text = log.read_text()
    sections = re.findall(r'^===== CLOCK_PIN (\S+) (min|max) =====$', text, re.M)
    coverage = ('Found 0 unannotated drivers.' in text and
                'Found 0 partially unannotated drivers.' in text)
    complete = (result.returncode == 0 and len(set(sections)) == 60 and
                text.count('===== END_CLOCK_PIN =====') == 60 and coverage and
                'COMPLETED: FIFO clock-pin insertion survey' in text)
    summary.append(dict(case=case, exit=result.returncode, sections=len(sections),
                        process_complete=complete, coverage=coverage))
    print('{} | {} | {}'.format(case, len(sections), complete), flush=True)
    if not complete:
        print(text[-5000:]); break
changed = [str(p) for p in tracked if hashlib.sha256(p.read_bytes()).hexdigest() != hashes[str(p)]]
(folder / 'run_summary.json').write_text(json.dumps(dict(cases=summary, changed_inputs=changed), indent=2))
archive = folder.parent / ('clock_insertion_results_' + stamp + '.zip')
with zipfile.ZipFile(str(archive), 'x', zipfile.ZIP_DEFLATED) as out:
    for p in sorted(folder.iterdir()): out.write(str(p), p.name)
print('Results archive:', archive)
print('Changed tracked inputs:', len(changed))
print('Clock-pin path presence, root reference and insertion extrema require review of raw reports.')
if changed or len(summary) != 15 or not all(s['process_complete'] for s in summary):
    raise SystemExit(1)
