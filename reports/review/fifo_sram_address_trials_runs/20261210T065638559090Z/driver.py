import json,re,subprocess
from pathlib import Path
from pins import resolve,word
IMAGE='ghcr.io/the-openroad-project/openlane:ff5509f65b17bfa4068d5336495ab1718987ff69-amd64'
def yquote(p):return '"'+str(p).replace('\\','\\\\').replace('"','\\"')+'"'
def yosys(script,log):
    with log.open('w') as out:code=subprocess.run(['yosys','-s',str(script)],stdout=out,stderr=subprocess.STDOUT).returncode
    if code:raise RuntimeError('Yosys failed; inspect '+str(log))
def openroad(root,script,log):
    cmd=['docker','run','--rm','-v',str(root)+':'+str(root)+':ro',IMAGE,'/build/bin/openroad','-exit',str(script)]
    with log.open('w') as out:code=subprocess.run(cmd,stdout=out,stderr=subprocess.STDOUT).returncode
    return code,log.read_text()
def export(job,name,design,standard,macro,linked=True):
    jf=job/(name+'.json');vf=job/(name+'.v');jf.write_text(json.dumps(design))
    text=''
    if linked:text='read_liberty -lib '+yquote(standard)+'\nread_liberty -lib '+yquote(macro)+'\n'
    text+='read_json '+yquote(jf)+'\n'
    if linked:text+='hierarchy -check -top fifo_async_sram\n'
    text+='write_verilog -noattr -norename '+yquote(vf)+'\n'
    script=job/(name+'_export.ys');script.write_text(text);yosys(script,job/(name+'_export.log'))
    return vf

def settings(run,job,depth,design,mapped,contract,periods,flags):
    pins=resolve(design,depth);(job/'pin_manifest.json').write_text(json.dumps(pins,indent=2))
    s='set logical_depth '+str(depth)+'\n'
    for name,path in [('std_lib',run/'lib/sky130_hd_tt_filtered.lib'),('macro_lib',run/'lib/sky130_sram_1kbyte_1rw1r_32x256_8_TT_1p8V_25C.lib'),('mapped_v',mapped),('clock_sdc',run/'reference_clocks.sdc'),('macro_name',pins['macro']),('std_library_name',contract['standard_library']),('condition_name',contract['operating_condition']),('wire_load_name',contract['wire_load'])]:s+='set '+name+' '+word(path)+'\n'
    for name in ('tech_lef','std_lef','macro_lef'):s+='set '+name+' '+word(run/'lef'/(name+'.lef'))+'\n'
    for name,value in flags.items():s+='set '+name+' '+str(int(value))+'\n'
    crossings=[];inter=[]
    for label,srcs,a,b,clock in [('wr2rd',pins['wr_publish'],pins['wr_sync1'],pins['wr_sync2'],'wr_clk'),('rd2wr',pins['rd_consume'],pins['rd_sync1'],pins['rd_sync2'],'rd_clk')]:
        for bit,(source,first,second) in enumerate(zip(srcs,a,b)):
            tag=label+'_'+str(bit);crossings.append([tag,source['Q'],first['D'],periods[clock]]);inter.append([tag,first['Q'],second['D']])
    for name,rows in [('crossings',crossings),('interstages',inter)]:s+='set '+name+' [list '+' '.join('[list '+' '.join(word(v) for v in row)+']' for row in rows)+']\n'
    s+='set capture_d [list '+' '.join(word(p['D']) for p in pins['capture'])+']\n'
    clocks=[n+'/CLK' for n,c in design['modules']['fifo_async_sram']['cells'].items() if {'D','Q','CLK'}.issubset(c['connections'])]+[pins['macro']+'/clk0',pins['macro']+'/clk1']
    s+='set all_clock_pins [list '+' '.join(word(v) for v in clocks)+']\nset all_clock_pin_count '+str(len(clocks))+'\n'
    return s,pins

NUM=r'[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?'
def analyze(text,pw,code,depth):
    parts=re.split(r'(?m)^===== CASE (.*?) =====\s*$',text);cases=[]
    for i in range(1,len(parts),2):
        label=parts[i];body=parts[i+1].partition('===== END CASE =====')[0];m=re.search('('+NUM+r')\s+slack \((MET|VIOLATED)\)',body)
        cases.append(dict(label=label,slack=float(m[1]) if m else None,status=m[2] if m else 'MISSING',fall_launch=bool(re.search(r'clock rd_clk\s+\(fall(?: edge)?\)',body))))
    errors=re.findall(r'(?m)^(?:Error:|FATAL:|\[ERROR[^\]]*\]).*$',text)
    target=64+6*pw+8
    complete=code==0 and not errors and len(cases)==target and all(c['status']!='MISSING' for c in cases) and ('COMPLETED: SRAM TT internal timing diagnostic depth='+str(depth)) in text
    electrical=text.partition('===== ELECTRICAL VIOLATIONS =====')[2]
    returns=[c for c in cases if c['label'].startswith('read_return')]
    return dict(read_falling_launch_confirmed=sum(c['fall_launch'] for c in returns),worst_read_setup_slack=min((c['slack'] for c in returns if c['slack'] is not None and c['label'].endswith('delay=max')),default=None),worst_read_hold_slack=min((c['slack'] for c in returns if c['slack'] is not None and c['label'].endswith('delay=min')),default=None),diagnostic_complete=complete,expected_cases=target,reported_cases=len(cases),timing_violation_rows=sum(c['status']=='VIOLATED' for c in cases),electrical_violation_rows=electrical.count('(VIOLATED)'),electrical_rows=[l for l in electrical.splitlines() if '(VIOLATED)' in l],sta_errors=errors,cases=cases)
