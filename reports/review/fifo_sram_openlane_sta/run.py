#!/usr/bin/env python3
"""TT pre-layout timing diagnostics. No external timing budget or signoff claim."""
import datetime
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import zipfile
from pins import resolve,word
from library_contract import describe

here=Path(__file__).resolve().parent
root=Path(os.environ.get('FIFO_REVIEW_ROOT',Path.home()/'ca_soc_engineering/full-stack-soc')).resolve()
expected=json.loads((here/'expected.json').read_text())
prior=root/'reports/review/fifo_sram_map_equiv_runs'/expected['mapping_run']
rtl=root/'reports/review/fifo_sram_v1/rtl'
clock_source=root/expected['clock_source']
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def verify(p,h):
    if not p.is_file() or sha(p)!=h:raise SystemExit('Missing or changed input: '+str(p))
if not shutil.which('yosys'):raise SystemExit('Yosys is required for name-preserving STA serialization.')
if not shutil.which('docker'):raise SystemExit('Docker is required; run this wrapper from WSL, outside the container.')
for n,h in expected['files'].items():verify(prior/n,h)
for n,h in expected['production'].items():verify(rtl/n,h)
verify(clock_source,expected['clock_source_sha256'])
periods={}
for name in ('wr_clk','rd_clk'):
    matches=re.findall(r'create_clock\s+-name\s+'+name+r'\s+-period\s+([0-9.]+)',clock_source.read_text())
    if len(matches)!=1 or float(matches[0])<=0:raise SystemExit('Clock reference not found exactly once: '+name)
    periods[name]=float(matches[0])
for d in (4,16,256):
    if 'Equivalence successfully proven!' not in (prior/('depth'+str(d))/'equivalence.log').read_text():raise SystemExit('Mapping equivalence not confirmed.')
stamp=datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%S%fZ')
run=root/'reports/review/fifo_sram_tt_sta_runs'/stamp
run.mkdir(parents=True,exist_ok=False)

image='ghcr.io/the-openroad-project/openlane:ff5509f65b17bfa4068d5336495ab1718987ff69-amd64'
image_check=subprocess.run(['docker','image','inspect',image],stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
if image_check.returncode:raise SystemExit('The previously used OpenLane image is unavailable: '+image_check.stdout.decode(errors='replace'))
(run/'docker_image_inspect.json').write_bytes(image_check.stdout)
pdk=Path(os.environ.get('FIFO_PDK',Path.home()/'.ciel/ciel/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A'))
view_sources={
 'tech_lef':Path(os.environ.get('FIFO_TECH_LEF',pdk/'libs.ref/sky130_fd_sc_hd/techlef/sky130_fd_sc_hd__nom.tlef')),
 'std_lef':Path(os.environ.get('FIFO_STD_LEF',pdk/'libs.ref/sky130_fd_sc_hd/lef/sky130_fd_sc_hd.lef')),
 'macro_lef':Path(os.environ.get('FIFO_MACRO_LEF',pdk/'libs.ref/sky130_sram_macros/lef/sky130_sram_1kbyte_1rw1r_32x256_8.lef')),
}
lef=run/'lef';lef.mkdir()
views={};view_provenance={}
for key,path in view_sources.items():
 if not path.is_file():raise SystemExit('Missing abstract view: '+str(path)+'; override its FIFO_*_LEF environment variable if stored elsewhere.')
 target=lef/(key+'.lef');shutil.copyfile(path,target);views[key]=target
 view_provenance[key]={'source':str(path),'sha256':sha(path)}
(run/'abstract_view_provenance.json').write_text(json.dumps(view_provenance,indent=2))
def tool_command(script):
 return ['docker','run','--rm','-v',str(root)+':'+str(root)+':ro',image,'/build/bin/openroad','-exit',str(script)]

lib=run/'lib';shutil.copytree(prior/'lib',lib)
std=lib/'sky130_hd_tt_filtered.lib'
macro=lib/'sky130_sram_1kbyte_1rw1r_32x256_8_TT_1p8V_25C.lib'
probe=run/'capabilities.tcl'
probe.write_text('help report_checks\nhelp report_check_types\nhelp report_pulse_width_checks\nhelp report_units\nhelp set_max_delay\nhelp check_setup\nputs "COMPLETED: capability probe"\n')
with (run/'capabilities.log').open('w') as out:
    probe_code=subprocess.run(tool_command(probe),stdout=out,stderr=subprocess.STDOUT).returncode
cap=(run/'capabilities.log').read_text()
if probe_code or 'COMPLETED: capability probe' not in cap:raise SystemExit('STA capability probe failed; inspect '+str(run/'capabilities.log'))
flags=dict(slew_supported='-max_slew' in cap,transition_supported='-max_transition' in cap,capacitance_supported='-max_capacitance' in cap,violators_supported='-violators' in cap,all_violators_supported='-all_violators' in cap,pulse_supported='-min_pulse_width' in cap,period_supported='-min_period' in cap,
    legacy_pulse_supported=bool(re.search(r'(?m)^\s*report_pulse_width_checks(?:\s|$)',cap)),
    units_supported=bool(re.search(r'(?m)^\s*report_units(?:\s|$)',cap)),ignore_latency_supported='-ignore_clock_latency' in cap)
(run/'capabilities.json').write_text(json.dumps(flags,indent=2))
contract=describe(std.read_text(),macro.read_text(),periods)
(run/'library_contract.json').write_text(json.dumps(contract,indent=2))
reference=run/'reference_clocks.sdc'
reference.write_text('# Isolated internal diagnostic. External budgets intentionally unassigned.\n'+''.join('create_clock -name '+n+' -period '+str(p)+' -waveform {0 '+str(p/2)+'} [get_ports '+n+']\n' for n,p in periods.items()))
shutil.copyfile(clock_source,run/'original_preliminary_constraints.sdc')
(run/'provenance.json').write_text(json.dumps(dict(mapping_source=str(prior),expected=expected,clock_reference_periods_ns=periods,clock_duty_cycle=0.5,wire_parasitics='explicit library wire-load estimate '+contract['wire_load']+'; no extraction',clock_network='ideal',external_io_delays='unassigned',external_output_load='unassigned',clock_uncertainty='unassigned; tool default zero used only diagnostically',clock_root_slew='tool-default ideal; not qualified',timing_signoff=False),indent=2))
number=r'[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?'
results=[]
try:
    for depth in (4,16,256):
        job=run/('depth'+str(depth));job.mkdir()
        source=prior/('depth'+str(depth));mapped=job/'fifo_async_sram_sta.v'
        shutil.copyfile(source/'fifo_async_sram_mapped.v',job/'reviewed_mapped.v')
        shutil.copyfile(source/'mapped.json',job/'mapped.json')
        export=job/'serialize_for_sta.ys'
        def yquote(path):return '"'+str(path).replace('\\','\\\\').replace('"','\\"')+'"'
        export.write_text('read_json '+yquote(job/'mapped.json')+'\nhierarchy -check -top fifo_async_sram\nwrite_verilog -noattr -norename '+yquote(mapped)+'\n')
        with (job/'serialization.log').open('w') as out:
            export_code=subprocess.run(['yosys','-s',str(export)],stdout=out,stderr=subprocess.STDOUT).returncode
        if export_code or not mapped.is_file():raise RuntimeError('Name-preserving netlist export failed: '+str(job/'serialization.log'))
        pins=resolve(json.loads((job/'mapped.json').read_text()),depth)
        (job/'pin_manifest.json').write_text(json.dumps(pins,indent=2))
        crossings=[];inter=[]
        for direction,srcs,first,second,clock in (
            ('wr2rd',pins['wr_publish'],pins['wr_sync1'],pins['wr_sync2'],'wr_clk'),
            ('rd2wr',pins['rd_consume'],pins['rd_sync1'],pins['rd_sync2'],'rd_clk')):
            for bit,(s,a,b) in enumerate(zip(srcs,first,second)):
                label=direction+'_'+str(bit)
                crossings.append([label,s['Q'],a['D'],periods[clock]])
                inter.append([label,a['Q'],b['D']])
        settings='set logical_depth '+str(depth)+'\n'
        for n,p in [('std_lib',std),('macro_lib',macro),('mapped_v',mapped),('clock_sdc',reference),('macro_name',pins['macro'])]:settings+='set '+n+' '+word(p)+'\n'
        for n,v in [('std_library_name',contract['standard_library']),('condition_name',contract['operating_condition']),('wire_load_name',contract['wire_load'])]:settings+='set '+n+' '+word(v)+'\n'
        clocks=[name+'/CLK' for name,c in json.loads((job/'mapped.json').read_text())['modules']['fifo_async_sram']['cells'].items() if {'D','Q','CLK'}.issubset(c['connections'])]
        clocks += [pins['macro']+'/clk0',pins['macro']+'/clk1']
        settings+='set all_clock_pins [list '+' '.join(word(v) for v in clocks)+']\nset all_clock_pin_count '+str(len(clocks))+'\n'
        for n,path in views.items():settings+='set '+n+' '+word(path)+'\n'
        for n,v in flags.items():settings+='set '+n+' '+str(int(v))+'\n'
        settings+='set capture_d [list '+' '.join(word(p['D']) for p in pins['capture'])+']\n'
        for name,rows in [('crossings',crossings),('interstages',inter)]:settings+='set '+name+' [list '+' '.join('[list '+' '.join(word(v) for v in row)+']' for row in rows)+']\n'
        tcl=job/'timing.tcl';tcl.write_text(settings+(here/'reports.tcl').read_text())
        log=job/'timing.log'
        print('Running TT internal timing depth '+str(depth)+'...',flush=True)
        with log.open('w') as out:code=subprocess.run(tool_command(tcl),stdout=out,stderr=subprocess.STDOUT).returncode
        text=log.read_text();sections=re.split(r'(?m)^===== CASE (.*?) =====\s*$',text)
        checks=[]
        for i in range(1,len(sections),2):
            label,body=sections[i],sections[i+1].partition('===== END CASE =====')[0]
            match=re.search('('+number+r')\s+slack \((MET|VIOLATED)\)',body)
            checks.append(dict(label=label,slack=float(match[1]) if match else None,status=match[2] if match else 'MISSING',read_launch_falling=bool(re.search(r'clock rd_clk\s+\(fall(?: edge)?\)',body))))
        target=64+2*pins['pw']+4*pins['pw']+8
        return_checks=[c for c in checks if c['label'].startswith('read_return')]
        errors=re.findall(r'(?m)^(?:Error:|FATAL:|\[ERROR[^\]]*\]).*$',text)
        operating_warning=bool(re.search(r'default_operating_condition.*not found',text))
        completed=code==0 and not errors and ('COMPLETED: SRAM TT internal timing diagnostic depth='+str(depth)) in text
        complete=completed and len(checks)==target and all(c['status']!='MISSING' for c in checks)
        read_slacks=[c['slack'] for c in return_checks if c['slack'] is not None]
        pulse_section=text.partition('===== CLOCK PULSE WIDTH =====')[2].partition('===== CLOCK MINIMUM PERIOD =====')[0]
        period_section=text.partition('===== CLOCK MINIMUM PERIOD =====')[2].partition('===== ELECTRICAL VIOLATIONS =====')[0]
        pulse_rows=len(re.findall('('+number+r')\s+slack \((?:MET|VIOLATED)\)',pulse_section))
        period_rows=len(re.findall('('+number+r')\s+slack \((?:MET|VIOLATED)\)',period_section))
        electrical=text.partition('===== ELECTRICAL VIOLATIONS =====')[2]
        row=dict(depth=depth,exit=code,diagnostic_complete=complete,reported_cases=len(checks),expected_cases=target,missing_cases=max(0,target-len(checks))+sum(c['status']=='MISSING' for c in checks),sta_errors=errors,operating_condition_warning=operating_warning,explicit_operating_condition_selected=('MODEL_SELECTED: '+contract['standard_library']+'/'+contract['operating_condition']) in text,explicit_wire_load_selected=('WIRE_MODEL_SELECTED: '+contract['wire_load']) in text,electrical_slew_report_available=flags['slew_supported'] or flags['transition_supported'],electrical_capacitance_report_available=flags['capacitance_supported'],timing_violation_rows=sum(c['status']=='VIOLATED' for c in checks),read_return_cases=len(return_checks),read_falling_launch_confirmed=sum(c['read_launch_falling'] for c in return_checks),worst_read_setup_slack=min((c['slack'] for c in return_checks if c['slack'] is not None and c['label'].endswith('delay=max')),default=None),worst_read_hold_slack=min((c['slack'] for c in return_checks if c['slack'] is not None and c['label'].endswith('delay=min')),default=None),electrical_violation_rows=electrical.count('(VIOLATED)'),pulse_check_rows=pulse_rows,minimum_period_check_rows=period_rows,clock_coverage_review_required=pulse_rows==0 or period_rows==0,pulse_width_report_available=flags['pulse_supported'] or flags['legacy_pulse_supported'],minimum_period_report_available=flags['period_supported'],timing_signoff=False)
        (job/'checks.json').write_text(json.dumps(checks,indent=2));results.append(row);print(json.dumps(row),flush=True)
        if not completed:
            print('\n'.join(text.splitlines()[-35:]),flush=True)
            break
finally:
    changed=[n for n,h in expected['production'].items() if not (rtl/n).is_file() or sha(rtl/n)!=h]
    if sha(clock_source)!=expected['clock_source_sha256']:changed.append(expected['clock_source'])
    (run/'summary.json').write_text(json.dumps(dict(jobs=results,changed_candidate_inputs=changed,timing_signoff=False),indent=2))
    for n in ('run.py','pins.py','reports.tcl','README.md','expected.json','library_contract.py'):shutil.copyfile(here/n,run/n)
    archive=run.parent/('fifo_sram_tt_sta_results_'+stamp+'.zip')
    with zipfile.ZipFile(str(archive),'x',zipfile.ZIP_DEFLATED) as z:
        for p in sorted(run.rglob('*')):
            if p.is_file():z.write(str(p),str(p.relative_to(run)))
    print('Changed candidate inputs/constraints:',len(changed));print('Results archive:',archive)
if len(results)!=3 or not all(r['diagnostic_complete'] for r in results) or changed:
    raise SystemExit('Internal diagnostic incomplete; upload the results archive.')
print('Internal TT timing reports complete. Review raw pulse-width, period, electrical and falling-edge checks. External budgets and physical signoff remain open.')
