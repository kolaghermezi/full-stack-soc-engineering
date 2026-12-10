"""Read existing Liberty metadata and scalar SRAM clock requirements."""
import re

def body(text,brace):
    depth=1;i=brace+1;start=i
    while i<len(text):
        if text.startswith('/*',i):
            end=text.find('*/',i+2)
            if end<0:raise ValueError('Unterminated comment')
            i=end+2;continue
        if text.startswith('//',i):
            end=text.find('\n',i+2);i=len(text) if end<0 else end+1;continue
        if text[i]=='"':
            i+=1
            while i<len(text):
                if text[i]=='\\':i+=2;continue
                if text[i]=='"':i+=1;break
                i+=1
            continue
        if text[i]=='{':depth+=1
        elif text[i]=='}':
            depth-=1
            if not depth:return text[start:i]
        i+=1
    raise ValueError('Unterminated group')

def named(text,kind,name):
    pat=r'\b'+kind+r'\s*\(\s*"?'+re.escape(name)+r'"?\s*\)\s*\{'
    matches=list(re.finditer(pat,text))
    if len(matches)!=1:raise ValueError('Expected one '+kind+' '+name)
    return body(text,matches[0].end()-1)

def scalar(text,key):
    match=re.search(r'\b'+key+r'\s*:\s*([+\-0-9.eE]+)\s*;',text)
    if not match:raise ValueError('Missing scalar '+key)
    return float(match[1])

def describe(std,macro,periods):
    lib=re.search(r'\blibrary\s*\(\s*"?([^"\s)]+)',std)[1]
    op=re.search(r'\bdefault_operating_conditions\s*:\s*"([^"]+)"',std)[1]
    oc=named(std,'operating_conditions',op)
    pvt={k:scalar(oc,k) for k in ('process','voltage','temperature')}
    for text in (std,macro):
        if not re.search(r'time_unit\s*:\s*"1ns"',text):raise ValueError('Expected ns Liberty units')
        for k,v in pvt.items():
            if abs(scalar(text,'nom_'+k)-v)>1e-6:raise ValueError('Nominal PVT mismatch: '+k)
    wire=re.search(r'\bdefault_wire_load\s*:\s*"([^"]+)"',std)[1]
    named(std,'wire_load',wire)
    clocks=[]
    for pin,clock in (('clk0','wr_clk'),('clk1','rd_clk')):
        contents=named(macro,'pin',pin)
        requirements={}
        for m in re.finditer(r'\btiming\s*\(\s*\)\s*\{',contents):
            block=body(contents,m.end()-1)
            kind=re.search(r'timing_type\s*:\s*"?([A-Za-z_]+)',block)
            if not kind or kind[1] not in ('min_pulse_width','minimum_period'):continue
            values=[]
            for edge in ('rise_constraint','fall_constraint'):
                table=named(block,edge,'scalar')
                val=re.search(r'values\s*\(\s*"([^"]+)"\s*\)',table)
                if not val or ',' in val[1] or float(val[1])<=0:raise ValueError('Expected positive scalar clock requirement')
                values.append(float(val[1]))
            requirements[kind[1]]=values
        if set(requirements)!= {'min_pulse_width','minimum_period'}:raise ValueError('Incomplete macro clock model')
        period=periods[clock];pw=requirements['min_pulse_width'];mp=max(requirements['minimum_period'])
        clocks.append(dict(pin=pin,clock=clock,reference_period_ns=period,reference_high_ns=period/2,reference_low_ns=period/2,minimum_high_ns=pw[0],minimum_low_ns=pw[1],minimum_period_ns=mp,reference_high_margin_ns=period/2-pw[0],reference_low_margin_ns=period/2-pw[1],reference_period_margin_ns=period-mp))
    return dict(standard_library=lib,operating_condition=op,pvt=pvt,wire_load=wire,wire_load_mode='top',macro_clock_reference_checks=clocks,physical_clock_acceptance=False)
