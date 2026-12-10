#!/usr/bin/env python3
import datetime,hashlib,json,os,shutil,subprocess,zipfile
from pathlib import Path
here=Path(__file__).resolve().parent
root=Path(os.environ.get('FIFO_REVIEW_ROOT',str(Path.home()/'ca_soc_engineering/full-stack-soc')))
pdk=Path(os.environ.get('FIFO_PDK',str(Path.home()/'.ciel/ciel/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A')))
macro=pdk/'libs.ref/sky130_sram_macros/verilog/sky130_sram_1kbyte_1rw1r_32x256_8.v'
lib=pdk/'libs.ref/sky130_sram_macros/lib/sky130_sram_1kbyte_1rw1r_32x256_8_TT_1p8V_25C.lib'
for tool in ('iverilog','vvp'):
 if not shutil.which(tool):raise SystemExit('Missing '+tool+'; run in Ubuntu/WSL with Icarus installed.')
for p in (macro,lib):
 if not p.is_file():raise SystemExit('Missing '+str(p))
expected=json.loads((here/'expected_inputs.json').read_text())
for name,p in [('macro',macro),('lib',lib),('baseline',root/'rtl/common/fifo_async.sv')]:
 if hashlib.sha256(p.read_bytes()).hexdigest()!=expected[name]:raise SystemExit('Expected source fingerprint differs: '+str(p))
stamp=datetime.datetime.utcnow().strftime('%Y%m%dT%H%M%S%fZ')
folder=root/'reports/review/fifo_sram_v1_runs'/stamp
folder.mkdir(parents=True,exist_ok=False)
rtl=[here/'rtl'/n for n in ('fifo_sram_read_ctrl.sv','fifo_sram_storage.sv','fifo_async_sram.sv')]
tb=here/'tb/tb_fifo_async_sram.sv'
inputs=rtl+[tb,macro,lib,root/'rtl/common/fifo_async.sv']
hashes={str(p):hashlib.sha256(p.read_bytes()).hexdigest() for p in inputs}
(folder/'input_hashes.json').write_text(json.dumps(hashes,indent=2))
for tool in ('iverilog','vvp'):
 r=subprocess.run([tool,'-V'],stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
 (folder/(tool+'_version.txt')).write_bytes(r.stdout)
results=[]
for depth in (4,16,256):
 for wh,rh in ((5,7),(9,4),(4,9)):
  name='d{}_w{}_r{}'.format(depth,2*wh,2*rh);log=folder/(name+'.log');exe=folder/(name+'.vvp')
  command=['iverilog','-g2012','-Wall','-s','tb_fifo_async_sram','-Ptb_fifo_async_sram.DEPTH='+str(depth),'-Ptb_fifo_async_sram.WH='+str(wh),'-Ptb_fifo_async_sram.RH='+str(rh),'-o',str(exe),str(tb)]+[str(p) for p in rtl]+[str(macro)]
  with log.open('w') as h:
   h.write('COMMAND: '+repr(command)+'\n');h.flush()
   c=subprocess.run(command,stdout=h,stderr=subprocess.STDOUT)
   v=subprocess.run(['vvp',str(exe)],stdout=h,stderr=subprocess.STDOUT) if c.returncode==0 else None
  text=log.read_text();passed=c.returncode==0 and v.returncode==0 and 'PASS depth=' in text and 'WARNING: Writing and reading' not in text
  results.append(dict(case=name,passed=passed,compile_exit=c.returncode,simulation_exit=(v.returncode if v else None)))
  print(name, 'PASS' if passed else 'REVIEW/FAIL',flush=True)
  if not passed:print(text[-5000:]);break
 if not results[-1]['passed']:break
for p in inputs:
 if hashlib.sha256(p.read_bytes()).hexdigest()!=hashes[str(p)]:raise SystemExit('Input changed: '+str(p))
(folder/'summary.json').write_text(json.dumps(results,indent=2))
for p in rtl+[tb,here/'README.md',here/'run.py']:
 (folder/p.name).write_bytes(p.read_bytes())
archive=folder.parent/('fifo_sram_v1_results_'+stamp+'.zip')
with zipfile.ZipFile(str(archive),'x',zipfile.ZIP_DEFLATED) as z:
 for p in folder.iterdir():
  if p.is_file() and p.suffix!='.vvp':z.write(str(p),p.name)
print('Results archive:',archive)
print('This new candidate has no formal, synthesis or physical timing signoff yet.')
if len(results)!=9 or not all(r['passed'] for r in results):raise SystemExit(1)
