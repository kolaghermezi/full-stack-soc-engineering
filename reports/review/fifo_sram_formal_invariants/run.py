#!/usr/bin/env python3
"""User-run formal experiment. Never modifies the reviewed candidate RTL."""
import datetime
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import zipfile

here = Path(__file__).resolve().parent
root = Path(os.environ.get('FIFO_REVIEW_ROOT', Path.cwd())).resolve()
rtl = root / 'reports/review/fifo_sram_v1/rtl'
base = root / 'reports/formal/fifo_sram_review'
expected = json.loads((here / 'expected.json').read_text())['rtl']
for tool in ('yosys', 'sby', 'z3'):
    if not shutil.which(tool):
        raise SystemExit('Missing tool: ' + tool + '. Run from the WSL formal environment.')
for name, digest in expected.items():
    p = rtl / name
    if not p.is_file() or hashlib.sha256(p.read_bytes()).hexdigest() != digest:
        raise SystemExit('Candidate missing or differs from the simulated/synthesized version: ' + str(p))
base.mkdir(parents=True, exist_ok=True)
run = Path(tempfile.mkdtemp(prefix='control_invariants_', dir=str(base)))
src = run / 'src'
src.mkdir()
for name in expected:
    (src / (name + '.original')).write_bytes((rtl / name).read_bytes())
top = (rtl / 'fifo_async_sram.sv').read_text()
if top.count('\nendmodule') != 1:
    raise SystemExit('Unexpected top module layout.')
monitor = (here / 'monitor.svfrag').read_text()
if hashlib.sha256(monitor.encode()).hexdigest() != '9aaae9073f9205d2ea04013087b0e9904e60c51dd715d8983d4d70f867b1ddf3':
    raise SystemExit('Original control monitor differs from the reviewed version.')
def replace_once(text, old, new):
    if text.count(old) != 1:
        raise SystemExit('Unexpected proof instrumentation marker: ' + old)
    return text.replace(old, new, 1)
# Expose read state and reset-history flags only in isolated proof copies.
top = replace_once(top, ' input wire wr_clk, wr_rst_n,',
    ' input wire wr_clk, wr_rst_n,\n input wire f_wr_reset_seen, f_rd_reset_seen, f_wr_fall_seen,')
top = replace_once(top, ' wire rd_en;', ' wire rd_en;\n wire [1:0] f_read_state;')
top = replace_once(top, '  .rd_clk(rd_clk), .rd_rst_n(rd_rst_n), .storage_empty(storage_empty),',
    '  .f_state(f_read_state),\n  .rd_clk(rd_clk), .rd_rst_n(rd_rst_n), .storage_empty(storage_empty),')
strengthening = (here / 'strengthening.svfrag').read_text()
(src / 'fifo_async_sram.sv').write_text(top.replace('\nendmodule', '\n' + monitor + '\n' + strengthening + '\nendmodule', 1))
readctrl = (rtl / 'fifo_sram_read_ctrl.sv').read_text()
readctrl = replace_once(readctrl, ' output wire consume', ' output wire [1:0] f_state,\n output wire consume')
readctrl = replace_once(readctrl, ' reg [1:0] state;', ' reg [1:0] state;\n assign f_state=state;')
(src / 'fifo_sram_read_ctrl.sv').write_text(readctrl)
for name in ('wrapper.sv', 'storage_formal.sv'):
    (src / name).write_bytes((here / name).read_bytes())
(run / 'tool_versions.txt').write_text(subprocess.check_output(['yosys', '-V']).decode() + subprocess.check_output(['z3', '--version']).decode())
(run / 'contract.json').write_text(json.dumps({
    'scope': 'digital control safety only; ideal two-stage pointer sampling',
    'reset': 'coordinated initial reset, both rising and falling edges observed; no runtime reset',
    'payload': 'unconstrained read-data abstraction; no payload correctness or macro timing claim',
    'production_rtl_sha256': expected,
    'no_lemma_assumptions': True,
    'strengthening': 'asserted reset history, pointer-frontier ages and read-state relations',
}, indent=2))
print('Results directory:', run, flush=True)
results = []
try:
    jobs = [('prove', d) for d in (4, 16, 256)] + [('cover', d) for d in (4, 16)]
    for mode, depth in jobs:
        task = '{}_d{}'.format(mode, depth)
        job = run / task
        job.mkdir()
        config = job / 'task.sby'
        define = ' -DGUIDED_COVER' if mode == 'cover' else ''
        config.write_text(
            '[options]\nmode ' + mode + '\ndepth ' + ('320' if mode == 'cover' else '12') +
            '\nmulticlock on\ntimeout 180\n\n[engines]\n' + 'smtbmc --unroll z3' + '\n\n[script]\n' +
            'read -formal -sv' + define + ' fifo_async_sram.sv fifo_sram_read_ctrl.sv storage_formal.sv wrapper.sv\n' +
            'chparam -set DEPTH ' + str(depth) + ' fifo_sram_control_formal\n' +
            'prep -top fifo_sram_control_formal -flatten\nopt_clean -purge\n' +
            'select -assert-none t:$mem*\nselect -clear\nwrite_json elaborated.json\n\n[files]\n' +
            ''.join(str(src / n) + '\n' for n in ('fifo_async_sram.sv', 'fifo_sram_read_ctrl.sv', 'storage_formal.sv', 'wrapper.sv'))
        )
        print('Running {}...'.format(task), flush=True)
        log = job / 'console.log'
        with log.open('w') as out:
            status = subprocess.run(['sby', '-d', str(job / 'work'), str(config)], stdout=out, stderr=subprocess.STDOUT).returncode
        status_file = job / 'work/status'
        verdict = status_file.read_text().strip() if status_file.exists() else 'MISSING'
        models = list((job / 'work').rglob('elaborated.json'))
        properties = 0
        if models:
            model = json.loads(models[0].read_text())
            cells = [c for m in model['modules'].values() for c in m.get('cells', {}).values()]
            properties = sum(c['type']=='$assert' or (c['type']=='$check' and c.get('parameters',{}).get('FLAVOR')=='assert') for c in cells)
        # Require assertion cells, excluding assumptions/covers. Source preservation is checked separately.
        passed = status == 0 and verdict.split()[0] == 'PASS' and properties >= 17
        row = dict(task=task, exit=status, status=verdict, assertion_cells=properties, passed=passed)
        results.append(row)
        print(json.dumps(row), flush=True)
        if not passed:
            print('\n'.join(log.read_text().splitlines()[-20:]), flush=True)
            break
finally:
    changed = [n for n,h in expected.items() if hashlib.sha256((rtl/n).read_bytes()).hexdigest()!=h]
    (run / 'summary.json').write_text(json.dumps({'jobs': results, 'changed_candidate_inputs': changed}, indent=2))
    (run / 'input_hashes.json').write_text(json.dumps({str(p.relative_to(run)): hashlib.sha256(p.read_bytes()).hexdigest() for p in run.rglob('*') if p.is_file() and 'work' not in p.parts}, indent=2))
    archive = base / (run.name + '.zip')
    with zipfile.ZipFile(str(archive), 'x', zipfile.ZIP_DEFLATED) as z:
        for p in sorted(run.rglob('*')):
            if p.is_file(): z.write(str(p), str(p.relative_to(run)))
    print('Changed candidate inputs:', len(changed))
    print('Results archive:', archive)
if len(results)!=5 or not all(r['passed'] for r in results):
    raise SystemExit('Formal control closure remains open. Upload the results archive; do not increase limits or weaken assertions yet.')
print('Control proofs and guided covers passed. Review assumptions and witnesses before acceptance; payload and macro timing remain open.')
