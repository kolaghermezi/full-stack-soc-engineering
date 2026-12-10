#!/usr/bin/env python3
"""Standard-cell mapping and controller/interface equivalence, no STA verdict."""
import datetime
import fnmatch
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import zipfile
from liberty_filter import filter_cells
from macro_cut import cut_macro, MACRO

here=Path(__file__).resolve().parent
root=Path(os.environ.get('FIFO_REVIEW_ROOT',Path.home()/'ca_soc_engineering/full-stack-soc')).resolve()
pdk=Path(os.environ.get('FIFO_PDK',Path.home()/'.ciel/ciel/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A'))
expected=json.loads((here/'expected.json').read_text())
rtl=root/'reports/review/fifo_sram_v1/rtl'
prior=root/'reports/formal/fifo_sram_review'/expected['payload_run']
standard=pdk/'libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib'
macro=pdk/'libs.ref/sky130_sram_macros/lib/sky130_sram_1kbyte_1rw1r_32x256_8_TT_1p8V_25C.lib'
excluded=root/'reports/synthesis/fifo_async_review/excluded.cells'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def verify(p,h):
    if not p.is_file() or sha(p)!=h:raise SystemExit('Missing or changed input: '+str(p))
def quote(p):return '"'+str(p).replace('\\','\\\\').replace('"','\\"')+'"'
if not shutil.which('yosys'):raise SystemExit('Missing yosys; use OpenLane or your WSL Yosys environment.')
for n,h in expected['production'].items():verify(rtl/n,h)
for n,h in expected['proof_records'].items():verify(prior/n,h)
verify(macro,expected['macro_lib_sha256'])
for p in (standard,excluded):
    if not p.is_file():raise SystemExit('Missing input: '+str(p))
for d in (4,16,256):
    for pre in (prior/('prove_d'+str(d)),prior/'control_dependencies'/('prove_d'+str(d))):
        if (pre/'work/status').read_text().split()[0]!='PASS':raise SystemExit('Formal dependency not PASS: '+str(pre))
        if 'Temporal induction successful.' not in (pre/'work/engine_0/logfile_induction.txt').read_text():raise SystemExit('Missing induction success.')
patterns=[s.strip() for s in excluded.read_text().splitlines() if s.strip() and not s.lstrip().startswith('#')]
if not patterns:raise SystemExit('Expected nonempty synthesis exclusion list.')
filtered,removed,allowed=filter_cells(standard.read_text(),patterns)
if not removed:raise SystemExit('Exclusion list matched no standard cells; inspect inputs.')
stamp=datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%S%fZ')
run=root/'reports/review/fifo_sram_map_equiv_runs'/stamp
src=run/'src';src.mkdir(parents=True,exist_ok=False)
for n in expected['production']:shutil.copyfile(rtl/n,src/n)
libs=run/'lib';libs.mkdir()
filtered_path=libs/'sky130_hd_tt_filtered.lib';filtered_path.write_text(filtered)
shutil.copyfile(macro,libs/macro.name)
shutil.copyfile(excluded,libs/'excluded.cells')
(run/'library_provenance.json').write_text(json.dumps(dict(standard_source=str(standard),standard_sha256=sha(standard),macro_source=str(macro),macro_sha256=sha(macro),excluded_source=str(excluded),excluded_sha256=sha(excluded),removed_cells=removed),indent=2))
(run/'formal_dependency.json').write_text(json.dumps(expected,indent=2))
(run/'tool_versions.txt').write_text(subprocess.check_output(['yosys','-V']).decode())
# Capture timing-tool command capabilities for the next stage, without
# constructing a physical database or applying guessed timing budgets.
capabilities={n:shutil.which(n) for n in ('yosys','openroad','sta')}
(run/'tool_inventory.json').write_text(json.dumps(capabilities,indent=2))
if capabilities['openroad']:
    with (run/'openroad_capabilities.log').open('w') as handle:
        subprocess.run(['openroad','-exit','/dev/stdin'],input='help report_check_types\nhelp report_checks\nhelp read_verilog\nhelp link_design\nhelp report_units\nhelp set_clock_uncertainty\n',text=True,stdout=handle,stderr=subprocess.STDOUT)
results=[]
def yosys_job(script,log):
    with log.open('w') as out:code=subprocess.run(['yosys','-s',str(script)],stdout=out,stderr=subprocess.STDOUT).returncode
    if code:
        print('\n'.join(log.read_text().splitlines()[-25:]),flush=True)
        raise RuntimeError('Yosys job failed: '+str(log))
try:
    for depth in (4,16,256):
        job=run/('depth'+str(depth));job.mkdir()
        script=job/'map.ys'
        script.write_text('read_liberty -lib '+quote(filtered_path)+'\nread_liberty -lib '+quote(macro)+'\n'+
            'read_verilog -sv -DSYNTHESIS '+' '.join(quote(src/n) for n in expected['production'])+'\n'+
            'chparam -set DEPTH '+str(depth)+' fifo_async_sram\nhierarchy -check -top fifo_async_sram\n'+
            'synth -top fifo_async_sram -flatten\ndelete t:$scopeinfo\ncheck -assert\nwrite_json '+quote(job/'gold_generic.json')+'\n'+
            'dfflibmap -liberty '+quote(filtered_path)+'\nabc -liberty '+quote(filtered_path)+'\nclean\ncheck -assert\n'+
            'select -assert-count 1 t:'+MACRO+'\nselect -assert-none t:$*\nselect -clear\nstat -liberty '+quote(filtered_path)+'\n'+
            'write_json '+quote(job/'mapped.json')+'\nwrite_verilog -noattr '+quote(job/'fifo_async_sram_mapped.v')+'\n')
        print('Mapping depth '+str(depth)+'...',flush=True)
        yosys_job(script,job/'mapping.log')
        mapped=json.loads((job/'mapped.json').read_text());top=mapped['modules']['fifo_async_sram'];cells=top['cells']
        macros=[(n,c) for n,c in cells.items() if c['type']==MACRO]
        if len(macros)!=1 or top.get('memories'):raise RuntimeError('Macro preservation or inferred-memory audit failed.')
        for c in cells.values():
            if c['type']!=MACRO and c['type'] not in allowed:raise RuntimeError('Unmapped or unknown cell: '+c['type'])
            if any(fnmatch.fnmatchcase(c['type'],p) for p in patterns):raise RuntimeError('Excluded cell used: '+c['type'])
        ports=top['ports'];pins=macros[0][1]['connections']
        if not(pins['clk0']==ports['wr_clk']['bits'] and pins['clk1']==ports['rd_clk']['bits'] and pins['web0']==['0'] and pins['wmask0']==['1']*4):raise RuntimeError('Macro clock/write-control audit failed.')
        ff=sum({'D','Q','CLK'}.issubset(c['connections']) for c in cells.values() if c['type']!=MACRO)
        if not 0<ff<256:raise RuntimeError('Unexpected mapped register count.')
        for kind,filename in (('gold','gold_generic.json'),('gate','mapped.json')):
            design=json.loads((job/filename).read_text())
            (job/(kind+'_cut.json')).write_text(json.dumps(cut_macro(design)))
        export=job/'export_cuts.ys'
        export.write_text('read_json '+quote(job/'gold_cut.json')+'\nwrite_verilog -noattr '+quote(job/'gold_cut.v')+'\ndesign -reset\nread_json '+quote(job/'gate_cut.json')+'\nwrite_verilog -noattr '+quote(job/'gate_cut.v')+'\n')
        yosys_job(export,job/'export_cuts.log')
        proof=''
        for kind in ('gold','gate'):
            proof+=('read_liberty -ignore_miss_func '+quote(filtered_path)+'\nread_verilog '+quote(job/(kind+'_cut.v'))+'\n'+
                   'hierarchy -check -top fifo_async_sram\nproc\nflatten\ndelete t:$scopeinfo\nopt\ncheck -assert\nselect -assert-none t:sky130*\nselect -clear\n'+
                   'design -stash '+kind+'\ndesign -reset\n')
        proof+=('design -copy-from gold -as gold fifo_async_sram\ndesign -copy-from gate -as gate fifo_async_sram\n'+
               'equiv_make gold gate equiv\nhierarchy -check -top equiv\nequiv_simple\nequiv_induct -seq 4\nequiv_status -assert\n')
        eq=job/'equiv.ys';eq.write_text(proof)
        print('Checking controller/interface equivalence depth '+str(depth)+'...',flush=True)
        yosys_job(eq,job/'equivalence.log')
        if 'Equivalence successfully proven!' not in (job/'equivalence.log').read_text():raise RuntimeError('Equivalence-success marker missing.')
        row=dict(depth=depth,mapped=True,equivalence=True,macro_instances=1,macro_instance_name=macros[0][0],flipflop_cells=ff,total_cells=len(cells),excluded_cells_used=0)
        results.append(row);print(json.dumps(row),flush=True)
except Exception as error:
    (run/'failure.txt').write_text(str(error));print(str(error),flush=True)
finally:
    changed=[n for n,h in expected['production'].items() if not (rtl/n).is_file() or sha(rtl/n)!=h]
    (run/'summary.json').write_text(json.dumps(dict(jobs=results,changed_candidate_inputs=changed,timing_signoff=False),indent=2))
    (run/'input_hashes.json').write_text(json.dumps({str(p.relative_to(run)):sha(p) for folder in (src,libs) for p in folder.iterdir() if p.is_file()},indent=2))
    for n in ('run.py','liberty_filter.py','macro_cut.py','README.md','expected.json'):shutil.copyfile(here/n,run/n)
    archive=run.parent/('fifo_sram_map_equiv_results_'+stamp+'.zip')
    with zipfile.ZipFile(str(archive),'x',zipfile.ZIP_DEFLATED) as z:
        for p in sorted(run.rglob('*')):
            if p.is_file():z.write(str(p),str(p.relative_to(run)))
    print('Changed candidate inputs:',len(changed));print('Results archive:',archive)
if len(results)!=3 or changed:raise SystemExit('Mapped synthesis/equivalence incomplete; upload the results archive.')
print('All three mapped controllers and SRAM interfaces proved equivalent. Macro timing and physical signoff remain open.')
