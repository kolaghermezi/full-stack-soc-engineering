#!/usr/bin/env python3
import datetime,hashlib,json,os,shutil,subprocess,zipfile
from pathlib import Path
here=Path(__file__).resolve().parent
root=Path(os.environ.get('FIFO_REVIEW_ROOT',str(Path.home()/'ca_soc_engineering/full-stack-soc')))
pdk=Path(os.environ.get('FIFO_PDK',str(Path.home()/'.ciel/ciel/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A')))
rtl=root/'reports/review/fifo_sram_v1/rtl'
lib=pdk/'libs.ref/sky130_sram_macros/lib/sky130_sram_1kbyte_1rw1r_32x256_8_TT_1p8V_25C.lib'
expected=json.loads((here/'expected.json').read_text())
if not shutil.which('yosys'):raise SystemExit('Missing yosys; use Ubuntu/WSL.')
for n,digest in expected['rtl'].items():
 p=rtl/n
 if not p.is_file() or hashlib.sha256(p.read_bytes()).hexdigest()!=digest:raise SystemExit('Source differs: '+str(p))
if not lib.is_file() or hashlib.sha256(lib.read_bytes()).hexdigest()!=expected['macro_lib_sha256']:raise SystemExit('Macro Liberty differs')
stamp=datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%S%fZ')
folder=root/'reports/review/fifo_sram_synth_runs'/stamp
(folder/'src').mkdir(parents=True,exist_ok=False)
for n in expected['rtl']:(folder/'src'/n).write_bytes((rtl/n).read_bytes())
(folder/'tool_version.txt').write_bytes(subprocess.check_output(['yosys','-V']))
(folder/'expected.json').write_bytes((here/'expected.json').read_bytes())
quote=lambda p:'"'+str(p).replace('\\','\\\\').replace('"','\\"')+'"'
macro='sky130_sram_1kbyte_1rw1r_32x256_8'
results=[]
for depth in (4,16,256):
 job=folder/('depth'+str(depth));job.mkdir()
 ys='read_liberty -lib '+quote(lib)+'\n'
 ys+='read_verilog -sv -DSYNTHESIS '+' '.join(quote(folder/'src'/n) for n in expected['rtl'])+'\n'
 ys+='chparam -set DEPTH '+str(depth)+' fifo_async_sram\n'
 ys+='hierarchy -check -top fifo_async_sram\nsynth -top fifo_async_sram -flatten\ncheck -assert\n'
 ys+='select -assert-count 1 t:'+macro+'\nselect -assert-none t:$mem*\nselect -clear\nstat\n'
 ys+='write_json '+quote(job/'netlist.json')+'\nwrite_verilog -noattr '+quote(job/'netlist.v')+'\n'
 script=job/'synth.ys';script.write_text(ys)
 with (job/'console.log').open('w') as h:r=subprocess.run(['yosys','-s',str(script)],stdout=h,stderr=subprocess.STDOUT)
 record={'depth':depth,'exit':r.returncode,'passed':False}
 if r.returncode==0:
  design=json.loads((job/'netlist.json').read_text());top=design['modules']['fifo_async_sram'];cells=top['cells']
  ms=[c for c in cells.values() if c['type']==macro]
  ff=sum('DFF' in c['type'].upper() for c in cells.values())
  pins=ms[0]['connections'] if len(ms)==1 else {}
  conn=(pins.get('clk0')==top['ports']['wr_clk']['bits'] and pins.get('clk1')==top['ports']['rd_clk']['bits'] and pins.get('web0')==['0'] and pins.get('wmask0')==['1']*4)
  passed=len(ms)==1 and not top.get('memories',{}) and 0<ff<256 and conn
  record.update(passed=passed,macro_instances=len(ms),flipflop_cells=ff,total_top_cells=len(cells),macro_clock_and_write_controls_correct=conn)
 results.append(record);print(json.dumps(record),flush=True)
 if not record['passed']:
  print((job/'console.log').read_text()[-5000:]);break
# Verify that the candidate source tree was untouched.
assert all(hashlib.sha256((rtl/n).read_bytes()).hexdigest()==v for n,v in expected['rtl'].items())
(folder/'summary.json').write_text(json.dumps(results,indent=2))
for name in ('run.py','README.md'):(folder/name).write_bytes((here/name).read_bytes())
archive=folder.parent/('fifo_sram_synth_results_'+stamp+'.zip')
with zipfile.ZipFile(str(archive),'x',zipfile.ZIP_DEFLATED) as z:
 for p in sorted(folder.rglob('*')):
  if p.is_file():z.write(str(p),str(p.relative_to(folder)))
print('Results archive:',archive)
print('Generic structural synthesis only; no standard-cell mapping, macro timing, formal or physical signoff.')
if len(results)!=3 or not all(r['passed'] for r in results):raise SystemExit(1)
