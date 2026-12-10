#!/usr/bin/env python3
import hashlib,json,os,re,subprocess,tempfile,zipfile
from pathlib import Path
here=Path(__file__).resolve().parent
root=Path(os.environ.get('FIFO_REVIEW_ROOT','/home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc'))
original=root/'rtl/common/fifo_async.sv'
rtl=original.read_bytes()
expected='86b1f47ec02c98be816bdd6f9fd5535154984feeb1b669d302c58f9d27fd3a99'
if hashlib.sha256(rtl).hexdigest()!=expected:
    raise SystemExit('RTL hash differs from reviewed snapshot; inspect before running.')
text=rtl.decode()
if len(re.findall(r'(?m)^endmodule\b',text))!=1:
    raise SystemExit('Expected one FIFO module.')
# This adds verification state only in the isolated copy under a new macro.
monitor=(here/'monitor.sv').read_text()
instrumented=re.sub(r'(?m)^endmodule\b',lambda m:monitor+'\nendmodule',text)
# Check exact textual restoration when the inserted monitor is removed.
assert instrumented.replace(monitor+'\nendmodule','endmodule',1)==text
base=root/'reports/formal/fifo_async_review';base.mkdir(parents=True,exist_ok=True)
run=Path(tempfile.mkdtemp(prefix='order_v2_32x16_',dir=str(base)))
(run/'fifo_async_original.sv').write_bytes(rtl)
(run/'fifo_async.sv').write_text(instrumented)
(run/'wrapper.sv').write_bytes((here/'wrapper.sv').read_bytes())
(run/'monitor.sv').write_bytes((here/'monitor.sv').read_bytes())
for mode,engine in (('prove','abc pdr'),('cover','smtbmc --unroll z3')):
    options='[options]\nmode '+mode+'\nmulticlock on\ntimeout 180\n'
    if mode=='cover':options+='depth 40\n'
    (run/(mode+'.sby')).write_text(options+'\n[engines]\n'+engine+'\n\n[script]\n'
        'read -formal -D FORMAL -D FIFO_ORDERING_MONITOR fifo_async.sv\n'
        'read -formal wrapper.sv\n'
        'chparam -set DATA_WIDTH 32 -set DEPTH 16 fifo_async_order_v2\n'
        'prep -top fifo_async_order_v2 -flatten\n\n[files]\n'
        +str(run/'fifo_async.sv')+'\n'+str(run/'wrapper.sv')+'\n')
(run/'input_hashes.json').write_text(json.dumps({p.name:hashlib.sha256(p.read_bytes()).hexdigest()
    for p in run.iterdir() if p.is_file()},indent=2))
(run/'tool_versions.txt').write_text(subprocess.check_output(['yosys','-V']).decode())
print('Results directory:',run,flush=True)
def package():
    archive=run.parent/(run.name+'.zip')
    with zipfile.ZipFile(str(archive),'w',zipfile.ZIP_DEFLATED) as z:
        for p in sorted(run.rglob('*')):
            if p.is_file():z.write(str(p),str(p.relative_to(run)))
    print('Results archive:',archive,flush=True)
results=[]
for mode in ('prove','cover'):
    print('Running ordering v2 '+mode+' 32x16...',flush=True)
    log=run/(mode+'_console.log')
    with log.open('w') as h:
        ret=subprocess.run(['sby','-d',str(run/mode),str(run/(mode+'.sby'))],cwd=str(root),stdout=h,stderr=subprocess.STDOUT)
    p=run/mode/'status';status=p.read_text().strip() if p.exists() else 'MISSING'
    results.append(dict(mode=mode,status=status,exit=ret.returncode))
    (run/'results.json').write_text(json.dumps(results,indent=2))
    print('STATUS:',status,flush=True);print('\n'.join(log.read_text().splitlines()[-25:]),flush=True)
    if ret.returncode:
        package();raise SystemExit('Stopped. Full log: '+str(log))
package()
