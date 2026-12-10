#!/usr/bin/env python3
"""Watched-bit payload proof with checked, non-circular control dependencies."""
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import zipfile

here=Path(__file__).resolve().parent
root=Path(os.environ.get('FIFO_REVIEW_ROOT',Path.cwd())).resolve()
base=root/'reports/formal/fifo_sram_review'
manifest=json.loads((here/'expected.json').read_text())
previous=base/manifest['control_run']
production=root/'reports/review/fifo_sram_v1/rtl'
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def verify(p,h):
    if not p.is_file() or digest(p)!=h:raise SystemExit('Missing or changed dependency: '+str(p))
def once(text,old,new):
    if text.count(old)!=1:raise SystemExit('Unexpected instrumentation marker: '+old)
    return text.replace(old,new,1)
for tool in ('yosys','sby','z3'):
    if not shutil.which(tool):raise SystemExit('Missing '+tool+'; run in the WSL formal environment.')
for n,h in manifest['production'].items():verify(production/n,h)
pdk=Path(os.environ.get('FIFO_PDK',Path.home()/'.ciel/ciel/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A'))
macro_model=pdk/manifest['macro_model']['path']
verify(macro_model,manifest['macro_model']['sha256'])
for n,h in manifest['sources'].items():verify(previous/'src'/n,h)
for n,h in manifest['proof_records'].items():verify(previous/n,h)
control_jobs={4:previous/'retained_proofs/prove_d4',16:previous/'retained_proofs/prove_d16',256:previous/'prove_d256_bitvector'}
for depth,p in control_jobs.items():
    if (p/'work/status').read_text().split()[0]!='PASS':raise SystemExit('Control dependency not PASS: '+str(p))
    for filename,marker in (('logfile_basecase.txt','Status: passed'),('logfile_induction.txt','Temporal induction successful.')):
        if marker not in (p/'work/engine_0'/filename).read_text():raise SystemExit('Control dependency incomplete: '+str(p))
run=Path(tempfile.mkdtemp(prefix='payload_watched_bit_',dir=str(base)))
src=run/'src';src.mkdir()
control=run/'control_dependencies';control.mkdir()
shutil.copyfile(macro_model,control/'selected_macro_model.v')
for d,p in control_jobs.items():shutil.copytree(p,control/('prove_d'+str(d)))
snapshot=control/'snapshot';snapshot.mkdir()
for n in manifest['sources']:shutil.copyfile(previous/'src'/n,snapshot/n)

# Discharge only the 46 previously proved control properties. The payload
# properties are appended AFTER conversion and therefore remain assertions.
top=(previous/'src/fifo_async_sram.sv').read_text()
wrapper=(previous/'src/wrapper.sv').read_text()
pattern=r'\bassert(?=\s*\()'
if len(re.findall(pattern,top))!=43 or len(re.findall(pattern,wrapper))!=3:
    raise SystemExit('Unexpected control assertion set; no payload proof started.')
top=re.sub(pattern,'assume',top)
wrapper=re.sub(pattern,'assume',wrapper)
ports='''  .f_slot(f_slot), .f_bit(f_bit), .f_mem_bit(f_mem_bit),
  .f_wen_q(f_wen_q), .f_waddr_q(f_waddr_q), .f_wbit_q(f_wbit_q),
  .f_ren_q(f_ren_q), .f_raddr_q(f_raddr_q), .f_return_bit(f_return_bit),
'''
top=once(top,' fifo_sram_storage u_storage (\n',' fifo_sram_storage u_storage (\n'+ports)
payload=(here/'payload.svfrag').read_text()
top=once(top,'\nendmodule','\n'+payload+'\nendmodule')
(src/'fifo_async_sram.sv').write_text(top)
(src/'wrapper.sv').write_text(wrapper)
shutil.copyfile(previous/'src/fifo_sram_read_ctrl.sv',src/'fifo_sram_read_ctrl.sv')
shutil.copyfile(here/'storage_payload.sv',src/'storage_formal.sv')
(run/'dependency.json').write_text(json.dumps({
    'control_run':str(previous),'verified_control_depths':[4,16,256],
    'control_properties_reused':46,'circular_dependencies':False,
    'justification':'The prior control proof allowed arbitrary read data at every step. The payload model restricts those outputs and cannot create new control behavior.',
    'manifest':manifest,'projection':'one arbitrary constant logical SRAM address and one arbitrary constant data bit; arbitrary selected accepted write',
    'macro_model':'posedge requests, negedge write commit and read return; analog timing excluded',
},indent=2))
(run/'tool_versions.txt').write_text(subprocess.check_output(['yosys','-V']).decode()+subprocess.check_output(['z3','--version']).decode())
print('Verified control dependencies: depths 4, 16 and 256.',flush=True)
print('Results directory:',run,flush=True)
results=[]
try:
    for mode,depth in (('prove',4),('cover',4),('prove',16),('cover',16),('prove',256)):
        name='{}_d{}'.format(mode,depth);job=run/name;job.mkdir()
        config=job/'task.sby'
        define=' -DGUIDED_COVER' if mode=='cover' else ''
        engine='smtbmc --unroll z3' if mode=='cover' else 'smtbmc --syn --unroll z3'
        names=('fifo_async_sram.sv','fifo_sram_read_ctrl.sv','storage_formal.sv','wrapper.sv')
        config.write_text('[options]\nmode '+mode+'\ndepth '+('320' if mode=='cover' else '12')+'\nmulticlock on\ntimeout 180\n\n[engines]\n'+engine+'\n\n[script]\n'+
            'read -formal -sv'+define+' '+' '.join(names)+'\nchparam -set DEPTH '+str(depth)+' fifo_sram_control_formal\n'+
            'prep -top fifo_sram_control_formal -flatten\nopt_clean -purge\nselect -assert-none t:$mem*\nselect -clear\nwrite_json elaborated.json\n\n[files]\n'+''.join(str(src/n)+'\n' for n in names))
        print('Running '+name+' watched-bit payload...',flush=True)
        log=job/'console.log'
        with log.open('w') as handle:code=subprocess.run(['sby','-d',str(job/'work'),str(config)],stdout=handle,stderr=subprocess.STDOUT).returncode
        status_file=job/'work/status';status=status_file.read_text().strip() if status_file.exists() else 'MISSING'
        assertions=assumptions=0
        models=list((job/'work').rglob('elaborated.json'))
        if models:
            model=json.loads(models[0].read_text())
            for m in model['modules'].values():
                for c in m.get('cells',{}).values():
                    kind=c.get('parameters',{}).get('FLAVOR',c['type'])
                    assertions+=kind in ('assert','$assert')
                    assumptions+=kind in ('assume','$assume')
        traces=list((job/'work').rglob('trace*.vcd')) if mode=='cover' else []
        passed=code==0 and status.split()[0]=='PASS' and assertions>0 and assumptions==(54 if mode=='cover' else 50)
        if mode=='cover':passed=passed and len(traces)>=2
        row=dict(task=name,exit=code,status=status,payload_assertion_cells=assertions,assumption_cells=assumptions,cover_traces=len(traces),passed=passed)
        results.append(row);print(json.dumps(row),flush=True)
        if not passed:
            print('\n'.join(log.read_text().splitlines()[-20:]),flush=True)
            break
finally:
    changed=[n for n,h in manifest['production'].items() if not (production/n).is_file() or digest(production/n)!=h]
    (run/'summary.json').write_text(json.dumps(dict(jobs=results,changed_candidate_inputs=changed,control_dependency_depths=[4,16,256]),indent=2))
    (run/'input_hashes.json').write_text(json.dumps({str(p.relative_to(run)):digest(p) for p in src.iterdir() if p.is_file()},indent=2))
    archive=base/(run.name+'.zip')
    with zipfile.ZipFile(str(archive),'x',zipfile.ZIP_DEFLATED) as z:
        for p in sorted(run.rglob('*')):
            if p.is_file():z.write(str(p),str(p.relative_to(run)))
    print('Changed candidate inputs:',len(changed));print('Results archive:',archive)
if len(results)!=5 or not all(r['passed'] for r in results) or changed:
    raise SystemExit('Payload verification remains open. Upload this results archive; do not weaken properties.')
print('Watched-bit payload jobs passed. Model/proof-chain and witness review required; analog CDC and macro timing remain open.')
