#!/usr/bin/env python3
"""Gate-level bitvector SMT continuation from verified control_remaining_uhq74ok5 sources."""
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
base = root / 'reports/formal/fifo_sram_review'
manifest = json.loads((here / 'expected.json').read_text())
previous = base / manifest['prior_run']
production = root / 'reports/review/fifo_sram_v1/rtl'
source_names = ('fifo_async_sram.sv', 'fifo_sram_read_ctrl.sv', 'storage_formal.sv', 'wrapper.sv')

def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def verify(p, expected):
    if not p.is_file() or digest(p) != expected:
        raise SystemExit('Missing or changed input; nothing started: ' + str(p))

for tool in ('yosys', 'sby', 'z3'):
    if not shutil.which(tool):
        raise SystemExit('Missing tool: ' + tool + '; use the WSL formal environment.')
for name, sha in manifest['production'].items():
    verify(production / name, sha)
for name, sha in manifest['sources'].items():
    verify(previous / 'src' / name, sha)
for name, sha in manifest['prior_proof_records'].items():
    verify(previous / name, sha)
for depth in (4, 16):
    job = previous / 'retained_proofs' / ('prove_d' + str(depth))
    if (job / 'work/status').read_text().split()[0] != 'PASS':
        raise SystemExit('Prior proof is not PASS: ' + str(job))
    if 'Temporal induction successful.' not in (job / 'work/engine_0/logfile_induction.txt').read_text():
        raise SystemExit('Induction success missing: ' + str(job))
    if 'Status: passed' not in (job / 'work/engine_0/logfile_basecase.txt').read_text():
        raise SystemExit('Basecase success missing: ' + str(job))

run = Path(tempfile.mkdtemp(prefix='control_bitvector_', dir=str(base)))
src = run / 'src'
src.mkdir()
for name in manifest['sources']:
    shutil.copyfile(previous / 'src' / name, src / name)
# Retain the complete two passing jobs and their provenance without rerunning.
retained = run / 'retained_proofs'
retained.mkdir()
for depth in (4, 16):
    shutil.copytree(previous / 'retained_proofs' / ('prove_d' + str(depth)), retained / ('prove_d' + str(depth)))
    shutil.copytree(previous / ('cover_d' + str(depth)), retained / ('cover_d' + str(depth)))
    if (previous / ('cover_d' + str(depth)) / 'work/status').read_text().split()[0] != 'PASS':
        raise SystemExit('Prior cover not PASS.')
shutil.copyfile(previous / 'tool_versions.txt', retained / 'tool_versions.txt')
(run / 'dependency.json').write_text(json.dumps({
    'prior_run': str(previous),
    'reused_pass': ['prove_d4', 'prove_d16', 'cover_d4', 'cover_d16'],
    'manifest': manifest,
    'new_jobs': ['prove_d256_bitvector'],
    'changes_to_proof_sources': 0,
    'changes_to_assertions_or_assumptions': 0,
}, indent=2))
(run / 'tool_versions.txt').write_text(subprocess.check_output(['yosys', '-V']).decode() + subprocess.check_output(['z3', '--version']).decode())
print('Retained depth-4/16 safety PASS records and cover witnesses.', flush=True)
print('Results directory:', run, flush=True)
results = []
try:
    for mode, depth in (('prove', 256),):
        name = 'prove_d256_bitvector'
        job = run / name
        job.mkdir()
        define = ' -DGUIDED_COVER' if mode == 'cover' else ''
        config = job / 'task.sby'
        options = '[options]\nmode ' + mode + '\nmulticlock on\ntimeout 180\n'
        options += 'depth 12\n'
        engine = 'smtbmc --syn --stbv z3'
        config.write_text(
            options + '\n[engines]\n' + engine + '\n\n[script]\n' +
            'read -formal -sv' + define + ' ' + ' '.join(source_names) + '\n' +
            'chparam -set DEPTH ' + str(depth) + ' fifo_sram_control_formal\n' +
            'prep -top fifo_sram_control_formal -flatten\nopt_clean -purge\n' +
            'select -assert-none t:$mem*\nselect -clear\nwrite_json elaborated.json\n\n[files]\n' +
            ''.join(str(src / n) + '\n' for n in source_names)
        )
        log = job / 'console.log'
        print('Running ' + name + '...', flush=True)
        with log.open('w') as out:
            code = subprocess.run(['sby', '-d', str(job / 'work'), str(config)], stdout=out, stderr=subprocess.STDOUT).returncode
        status_file = job / 'work/status'
        verdict = status_file.read_text().strip() if status_file.exists() else 'MISSING'
        assertion_count = 0
        models = list((job / 'work').rglob('elaborated.json'))
        if models:
            model = json.loads(models[0].read_text())
            assertion_count = sum(c['type']=='$assert' or (c['type']=='$check' and c.get('parameters',{}).get('FLAVOR')=='assert') for m in model['modules'].values() for c in m.get('cells', {}).values())
        traces = list((job / 'work').rglob('trace*.vcd')) if mode == 'cover' else []
        passed = code == 0 and verdict.split()[0] == 'PASS' and assertion_count == 46
        if mode == 'cover':
            passed = passed and len(traces) > 0
        row = dict(task=name, exit=code, status=verdict, assertion_cells=assertion_count, cover_traces=len(traces), passed=passed)
        results.append(row)
        print(json.dumps(row), flush=True)
        if not passed:
            print('\n'.join(log.read_text().splitlines()[-15:]), flush=True)
        # Each remaining job is independent. Preserve results even if another
        # job is unresolved; no failed property is assumed by a later job.
finally:
    changed = [n for n,h in manifest['production'].items() if not (production/n).is_file() or digest(production/n)!=h]
    source_changes = [n for n,h in manifest['sources'].items() if digest(src/n)!=h]
    summary = dict(retained_pass=['prove_d4', 'prove_d16', 'cover_d4', 'cover_d16'], jobs=results, changed_candidate_inputs=changed, changed_proof_sources=source_changes)
    (run / 'summary.json').write_text(json.dumps(summary, indent=2))
    (run / 'input_hashes.json').write_text(json.dumps({str(p.relative_to(run)):digest(p) for p in src.iterdir() if p.is_file()}, indent=2))
    archive = base / (run.name + '.zip')
    with zipfile.ZipFile(str(archive), 'x', zipfile.ZIP_DEFLATED) as output:
        for p in sorted(run.rglob('*')):
            if p.is_file(): output.write(str(p), str(p.relative_to(run)))
    print('Changed candidate inputs:', len(changed))
    print('Changed proof sources:', len(source_changes))
    print('Results archive:', archive)
if len(results) != 1 or not all(r['passed'] for r in results) or changed or source_changes:
    raise SystemExit('Remaining control closure is incomplete. Upload the results archive.')
print('Remaining control jobs passed; review cover witnesses and proof scope. Payload, analog CDC and macro timing remain separate.')
