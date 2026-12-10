#!/usr/bin/env python3
"""Run a new watched-transaction proof against a frozen current RTL snapshot."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile
import zipfile

here=Path(__file__).resolve().parent
root=Path(os.environ.get('FIFO_REVIEW_ROOT', '/home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc'))
base=root/'reports/formal/fifo_async_review'
base.mkdir(parents=True,exist_ok=True)
rtl=root/'rtl/common/fifo_async.sv'
if not rtl.is_file():
    raise SystemExit('Missing RTL: '+str(rtl))
rtl_bytes=rtl.read_bytes()
if hashlib.sha256(rtl_bytes).hexdigest() != '86b1f47ec02c98be816bdd6f9fd5535154984feeb1b669d302c58f9d27fd3a99':
    raise SystemExit('RTL differs from the reviewed occupancy snapshot; inspect before proceeding.')
run=Path(tempfile.mkdtemp(prefix='watched_order_32x16_',dir=str(base)))
top='fifo_async_watched_order_formal'
(run/'fifo_async.sv').write_bytes(rtl_bytes)
(run/(top+'.sv')).write_bytes((here/(top+'.sv')).read_bytes())
for mode,engine in (('prove','abc pdr'),('cover','smtbmc --unroll z3')):
    options='[options]\nmode '+mode+'\nmulticlock on\ntimeout 180\n'
    if mode=='cover': options+='depth 40\n'
    config=run/(mode+'.sby')
    config.write_text(options+'\n[engines]\n'+engine+'\n\n[script]\n'
        'read -formal -D FORMAL fifo_async.sv\n'
        'read -formal -D FORMAL '+top+'.sv\n'
        'chparam -set DATA_WIDTH 32 -set DEPTH 16 '+top+'\n'
        'prep -top '+top+' -flatten\n'
        '\n[files]\n'+str(run/'fifo_async.sv')+'\n'+str(run/(top+'.sv'))+'\n')
(run/'input_hashes.json').write_text(json.dumps({p.name:hashlib.sha256(p.read_bytes()).hexdigest()
    for p in run.iterdir() if p.is_file()},indent=2))
(run/'tool_versions.txt').write_text(subprocess.check_output(['yosys','-V']).decode())
print('Results directory:',run,flush=True)
def archive_results():
    archive=run.parent/(run.name+'.zip')
    with zipfile.ZipFile(str(archive),'w',zipfile.ZIP_DEFLATED) as z:
        for path in sorted(run.rglob('*')):
            if path.is_file(): z.write(str(path),str(path.relative_to(run)))
    print('Results archive:',archive,flush=True)

results=[]
for mode in ('prove','cover'):
    print('Running watched-transaction '+mode+' 32x16...',flush=True)
    log=run/(mode+'_console.log')
    with log.open('w') as h:
        result=subprocess.run(['sby','-d',str(run/mode),str(run/(mode+'.sby'))],
            cwd=str(root),stdout=h,stderr=subprocess.STDOUT)
    status=run/mode/'status'
    status_text=status.read_text().strip() if status.exists() else 'MISSING'
    results.append(dict(mode=mode,status=status_text,exit=result.returncode))
    (run/'results.json').write_text(json.dumps(results,indent=2))
    print('STATUS:',status_text,flush=True)
    print('\n'.join(log.read_text().splitlines()[-25:]),flush=True)
    if result.returncode:
        archive_results()
        raise SystemExit('Stopped. Full log: '+str(log))
print('Watched-transaction safety proved; selected-word cover reached.')

archive_results()
