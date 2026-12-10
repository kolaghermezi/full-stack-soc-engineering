#!/usr/bin/env python3
"""Isolated address-buffer experiments plus separate clock-detector calibration."""
import datetime,hashlib,json,os,re,shutil,subprocess,zipfile
from pathlib import Path
from repair import add_address_buffers
from macro_cut import cut_macro
from library_contract import named,describe
from driver import IMAGE,NUM,export,yosys,yquote,openroad,settings,analyze

here=Path(__file__).resolve().parent
root=Path(os.environ.get('FIFO_REVIEW_ROOT',Path.home()/'ca_soc_engineering/full-stack-soc')).resolve()
expected=json.loads((here/'expected.json').read_text())
prior=root/'reports/review/fifo_sram_tt_sta_runs'/expected['reference_run']
rtl=root/'reports/review/fifo_sram_v1/rtl'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def verify(p,h):
 if not p.is_file() or sha(p)!=h:raise SystemExit('Missing or changed input: '+str(p))
for tool in ('yosys','docker'):
 if not shutil.which(tool):raise SystemExit('Missing '+tool+'; run this wrapper from WSL, outside the container.')
for n,h in expected['files'].items():verify(prior/n,h)
for n,h in expected['production'].items():verify(rtl/n,h)
verify(root/expected['clock_source'],expected['clock_source_sha256'])
inspect=subprocess.run(['docker','image','inspect',IMAGE],stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
if inspect.returncode:raise SystemExit('The existing OpenLane image is unavailable: '+inspect.stdout.decode(errors='replace'))
if expected.get('image_id') and json.loads(inspect.stdout)[0]['Id']!=expected['image_id']:raise SystemExit('OpenLane image identity changed.')
stamp=datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%S%fZ')
run=root/'reports/review/fifo_sram_address_trials_runs'/stamp
run.mkdir(parents=True,exist_ok=False)
for sub in ('lib','lef'):shutil.copytree(prior/sub,run/sub)
shutil.copyfile(prior/'reference_clocks.sdc',run/'reference_clocks.sdc')
flags=json.loads((prior/'capabilities.json').read_text())
(run/'capabilities.json').write_text(json.dumps(flags,indent=2))
(run/'docker_image_inspect.json').write_bytes(inspect.stdout)
standard=run/'lib/sky130_hd_tt_filtered.lib'
macro=run/'lib/sky130_sram_1kbyte_1rw1r_32x256_8_TT_1p8V_25C.lib'
periods={v['clock']:v['reference_period_ns'] for v in json.loads((prior/'library_contract.json').read_text())['macro_clock_reference_checks']}
contract=describe(standard.read_text(),macro.read_text(),periods)
(run/'library_contract.json').write_text(json.dumps(contract,indent=2))
# Only cells present in the filtered, previously approved library are used.
masters={n:'sky130_fd_sc_hd__buf_'+str(n) for n in (4,8,12)}
for master in masters.values():
 cell=named(standard.read_text(),'cell',master);pin=named(cell,'pin','X')
 function=re.search(r'function\s*:\s*"([^"]+)"',pin)
 if not function or re.sub(r'[\s()]','',function[1])!='A':raise SystemExit('Buffer is not the expected non-inverting A-to-X cell: '+master)
(run/'provenance.json').write_text(json.dumps(dict(expected=expected,approved_baseline_unchanged=True,source_macro_slew_limit_ns=0.04,buffer_choices=masters,limits_relaxed=False,automatic_promotion=False),indent=2))
results=[];calibrations=[]
try:
 for depth in (4,16,256):
  baseline=json.loads((prior/('depth'+str(depth))/'mapped.json').read_text())
  for drives in ((4,),(8,),(12,),(4,12),(8,12)):
   label='buf'+'_'.join(str(v) for v in drives);job=run/('depth'+str(depth))/label;job.mkdir(parents=True)
   design,added=add_address_buffers(baseline,depth,[masters[v] for v in drives])
   (job/'preservation_audit.json').write_text(json.dumps(dict(original_cells_preserved=True,only_original_connections_changed=['u_storage.u_mem/addr0','u_storage.u_mem/addr1'],added_buffers=added),indent=2))
   mapped=export(job,'candidate',design,standard,macro)
   # Common arbitrary macro responses; observe every SRAM input on both sides.
   for kind,net in (('gold',baseline),('gate',design)):export(job,kind+'_cut',cut_macro(net),standard,macro,linked=False)
   proof=''
   for kind in ('gold','gate'):
    proof+=('read_liberty -ignore_miss_func '+yquote(standard)+'\nread_verilog '+yquote(job/(kind+'_cut.v'))+'\nhierarchy -check -top fifo_async_sram\nproc\nflatten\ndelete t:$scopeinfo\nopt\ncheck -assert\nselect -assert-none t:sky130*\nselect -clear\ndesign -stash '+kind+'\ndesign -reset\n')
   proof+=('design -copy-from gold -as gold fifo_async_sram\ndesign -copy-from gate -as gate fifo_async_sram\nequiv_make gold gate equiv\nhierarchy -check -top equiv\nequiv_simple\nequiv_induct -seq 4\nequiv_status -assert\n')
   eq=job/'equivalence.ys';eq.write_text(proof)
   print('Depth '+str(depth)+' / '+label+': equivalence...',flush=True)
   yosys(eq,job/'equivalence.log')
   if 'Equivalence successfully proven!' not in (job/'equivalence.log').read_text():raise RuntimeError('Equivalence success missing: '+str(job))
   text,pins=settings(run,job,depth,design,mapped,contract,periods,flags)
   script=job/'timing.tcl';script.write_text(text+(here/'reports.tcl').read_text())
   code,log=openroad(root,script,job/'timing.log')
   stats=analyze(log,pins['pw'],code,depth)
   cases=stats.pop('cases');(job/'checks.json').write_text(json.dumps(cases,indent=2))
   row=dict(depth=depth,variant=label,added_buffers=len(added),equivalence=True,**stats)
   row['eligible_reference_trial']=stats['diagnostic_complete'] and stats['read_falling_launch_confirmed']==64 and stats['timing_violation_rows']==0 and stats['electrical_violation_rows']==0
   row['timing_signoff']=False;results.append(row)
   print(json.dumps({k:v for k,v in row.items() if k not in ('electrical_rows','sta_errors')}),flush=True)
   if not stats['diagnostic_complete']:raise RuntimeError('Trial diagnostic incomplete; inspect '+str(job/'timing.log'))
 # Clock checks are calibrated against the UNREPAIRED baseline, in separate
 # processes. These counterfactual clocks never enter a repair timing report.
 depth=16;baseline=json.loads((prior/'depth16/mapped.json').read_text())
 cal=run/'clock_calibration';cal.mkdir();baseline_v=cal/'baseline.v'
 shutil.copyfile(prior/'depth16/fifo_async_sram_sta.v',baseline_v)
 for label,wp,rp,prop in (('reference_ideal',10.0,14.0,False),('short_ideal',0.2,0.2,False),('reference_wire_propagated',10.0,14.0,True),('short_wire_propagated',0.2,0.2,True)):
  job=cal/label;job.mkdir()
  text,_=settings(run,job,depth,baseline,baseline_v,contract,periods,flags)
  text+='set test_wr_period '+str(wp)+'\nset test_rd_period '+str(rp)+'\nset propagate '+str(int(prop))+'\n'
  script=job/'calibration.tcl';script.write_text(text+(here/'calibration.tcl').read_text())
  code,log=openroad(root,script,job/'calibration.log')
  pulse=log.partition('===== CAL PULSE =====')[2].partition('===== CAL PERIOD =====')[0]
  period=log.partition('===== CAL PERIOD =====')[2].partition('===== CAL END =====')[0]
  errors=re.findall(r'(?m)^(?:Error:|FATAL:|\[ERROR[^\]]*\]).*$',log)
  row=dict(profile=label,write_period_ns=wp,read_period_ns=rp,wire_model_propagated_clock=prop,completed=code==0 and not errors and 'COMPLETED: clock detector calibration' in log,pulse_rows=len(re.findall('('+NUM+r')\s+slack \((?:MET|VIOLATED)\)',pulse)),pulse_violation_rows=pulse.count('(VIOLATED)'),period_rows=len(re.findall('('+NUM+r')\s+slack \((?:MET|VIOLATED)\)',period)),period_violation_rows=period.count('(VIOLATED)'),sta_errors=errors,physical_clock_acceptance=False)
  calibrations.append(row);print('Clock calibration: '+json.dumps(row),flush=True)
except Exception as error:
 (run/'failure.txt').write_text(str(error));print(str(error),flush=True)
finally:
 changed=[n for n,h in expected['production'].items() if not (rtl/n).is_file() or sha(rtl/n)!=h]
 if sha(root/expected['clock_source'])!=expected['clock_source_sha256']:changed.append(expected['clock_source'])
 eligible={str(d):[r['variant'] for r in results if r['depth']==d and r['eligible_reference_trial']] for d in (4,16,256)}
 (run/'summary.json').write_text(json.dumps(dict(trials=results,clock_calibrations=calibrations,eligible_reference_trials=eligible,changed_candidate_inputs_or_constraints=changed,automatic_promotion=False,timing_signoff=False),indent=2))
 for name in ('run.py','driver.py','repair.py','macro_cut.py','pins.py','library_contract.py','reports.tcl','calibration.tcl','README.md','expected.json'):shutil.copyfile(here/name,run/name)
 archive=run.parent/('fifo_sram_address_trials_results_'+stamp+'.zip')
 with zipfile.ZipFile(str(archive),'x',zipfile.ZIP_DEFLATED) as z:
  for p in sorted(run.rglob('*')):
   if p.is_file():z.write(str(p),str(p.relative_to(run)))
 print('Changed candidate inputs/constraints:',len(changed));print('Eligible reference trials:',json.dumps(eligible));print('Results archive:',archive)
if len(results)!=15 or len(calibrations)!=4 or not all(c['completed'] for c in calibrations) or changed:raise SystemExit('Experiment incomplete; upload the archive.')
print('Trials completed. No candidate promoted. Clock calibration is a detector test, not physical signoff. Upload results for review.')
