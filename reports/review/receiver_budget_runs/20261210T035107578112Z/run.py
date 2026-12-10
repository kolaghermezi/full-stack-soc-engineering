#!/usr/bin/env python3
"""Python 3.6 compatible. Characterize candidates, not assumed receiver loads."""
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
root = Path(os.environ['FIFO_REVIEW_ROOT']); pdk = Path(os.environ['FIFO_PDK'])
manifest = json.loads((here/'input_fingerprints.json').read_text())
for item in manifest:
    p=root/item['path']
    if not p.is_file() or hashlib.sha256(p.read_bytes()).hexdigest()!=item['sha256']:
        raise SystemExit('Fingerprint mismatch: '+str(p))
loads=(0,5,10,20,50)  # fF; candidate points, not a rated range
jobs=[]
for load in loads:
    for cell in ('tt_025C_1v80','ss_100C_1v60','ss_n40C_1v60','ff_100C_1v95','ff_n40C_1v95'):
        lib=pdk/('libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__'+cell+'.lib')
        for rc in ('min','nominal','max'):
            spef=root/('build/fifo_async/review/rcx_ss_branched_'+rc)/('fifo_async_ss_branched_'+rc+'.spef')
            for p in (lib,spef):
                if not p.is_file():raise SystemExit('Missing input: '+str(p))
            jobs.append((load,cell+'_rc_'+rc,lib,spef))
odb=root/'build/fifo_async/review/detailed_route_ss_branched/fifo_async_detailed_route_ss_branched.odb'
tracked={root/i['path'] for i in manifest};tracked.add(odb)
tracked.update(p for _,_,lib,spef in jobs for p in (lib,spef))
hashes={str(p):hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(tracked)}
stamp=datetime.datetime.utcnow().strftime('%Y%m%dT%H%M%S%fZ')
folder=root/'reports/review/receiver_budget_runs'/stamp
folder.mkdir(parents=True,exist_ok=False)
(folder/'input_hashes.json').write_text(json.dumps(hashes,indent=2))
for name in ('run.py','receiver_load.tcl','input_fingerprints.json','RECEIVER_BUDGET.md'):
    (folder/name).write_bytes((here/name).read_bytes())
rows=[];summary=[];number=r'[+-]?(?:\d+(?:\.\d*)?|\.\d+)'
print('Load fF | case | records/140 | electrical rows | complete',flush=True)
for load,case,lib,spef in jobs:
    env=os.environ.copy();env.update(FIFO_STA_CASE='receiver_{}ff_{}_{}'.format(load,case,stamp),FIFO_EXTERNAL_LOAD_FF=str(load),FIFO_STA_LIB=str(lib),FIFO_STA_SPEF=str(spef))
    log=folder/('{}ff_{}.log'.format(load,case))
    with log.open('w') as h:
        result=subprocess.run(['openroad','-exit',str(here/'receiver_load.tcl')],env=env,stdout=h,stderr=subprocess.STDOUT)
    text=log.read_text();case_rows=[]
    chunks=re.split(r'^===== LOAD_(PAYLOAD|CONTROL|DOMAIN) (.*?) =====$',text,flags=re.M)
    for i in range(1,len(chunks),3):
        kind,header,body=chunks[i:i+3];fields=header.split()
        if kind=='DOMAIN':endpoint='domain';clock,delay=fields
        else:endpoint,clock,delay=fields
        arrival=re.search(r'^\s*('+number+r')\s+data arrival time',body,re.M)
        slack=re.search(r'('+number+r')\s+slack \(([^)]+)\)',body)
        launch=re.search(r'^\s*('+number+r')\s+('+number+r')\s+clock (wr_clk|rd_clk) \(rise edge\)',body,re.M)
        if not (arrival and slack and launch):continue
        case_rows.append(dict(load_ff=load,case=case,kind=kind,endpoint=endpoint,clock=clock,delay=delay,root_to_endpoint_ns=round(float(arrival[1])-float(launch[2]),6),reported_slack_ns=float(slack[1]),status=slack[2]))
    marker='===== LOADED ELECTRICAL VIOLATIONS ====='
    electrical=text.partition(marker)[2]
    nbad=electrical.count('(VIOLATED)') if marker in text else None
    coverage=('Found 0 unannotated drivers.' in text and 'Found 0 partially unannotated drivers.' in text)
    unit_ok=bool(re.search(r'(?m)^\s*capacitance\s+1pF\s*$',text))
    keys={(r['kind'],r['endpoint'],r['clock'],r['delay']) for r in case_rows}
    counts={k:sum(r['kind']==k for r in case_rows) for k in ('PAYLOAD','CONTROL','DOMAIN')}
    complete=(result.returncode==0 and len(keys)==140 and len(case_rows)==140 and counts=={'PAYLOAD':128,'CONTROL':8,'DOMAIN':4} and coverage and unit_ok and marker in text and 'COMPLETED: FIFO receiver load characterization' in text)
    warnings=re.findall(r'^.*(?:WARNING|ERROR).*$',text,re.M)
    summary.append(dict(load_ff=load,case=case,exit=result.returncode,complete=complete,electrical_rows=nbad,coverage=coverage,capacitance_unit_verified=unit_ok,warnings=warnings))
    rows.extend(case_rows)
    print('{} | {} | {} | {} | {}'.format(load,case,len(case_rows),nbad,complete),flush=True)
    if not complete:
        print(text[-4000:]);break
if rows:
    with (folder/'timing_paths.csv').open('w',newline='') as h:
        w=csv.DictWriter(h,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
# Data-only summary. Receiver requirements are unspecified, so no final pass is inferred.
byload=[]
for load in loads:
    rr=[r for r in rows if r['load_ff']==load and r['kind']=='PAYLOAD']
    cases=[s for s in summary if s['load_ff']==load]
    if not rr:continue
    def extreme(clock,delay,func):
        q=[r['root_to_endpoint_ns'] for r in rr if r['clock']==clock and r['delay']==delay]
        return func(q) if q else None
    byload.append(dict(load_ff=load,cases=len(cases),complete_cases=sum(s['complete'] for s in cases),write_root_max_ns=extreme('wr_clk','max',max),read_root_max_ns=extreme('rd_clk','max',max),read_root_min_ns=extreme('rd_clk','min',min),electrical_rows=sum(s['electrical_rows'] or 0 for s in cases)))
changed=[str(p) for p in tracked if hashlib.sha256(p.read_bytes()).hexdigest()!=hashes[str(p)]]
(folder/'run_summary.json').write_text(json.dumps(dict(cases=summary,by_load=byload,changed_inputs=changed),indent=2))
archive=folder.parent/('receiver_budget_results_'+stamp+'.zip')
with zipfile.ZipFile(str(archive),'x',zipfile.ZIP_DEFLATED) as z:
    for p in sorted(folder.iterdir()):z.write(str(p),p.name)
print('Results archive:',archive)
print('Changed tracked inputs:',len(changed))
print('Loaded electrical/local checks, control-output bounds and receiver budgets require review.')
print('Cross-clock payload slack retains the provisional phase pairing; it is not a protocol verdict.')
if changed or len(summary)!=75 or not all(s['complete'] for s in summary):raise SystemExit(1)
