"""Insert non-inverting leaf buffers on active SRAM address inputs only."""
import copy
from math import log2
from macro_cut import MACRO

def add_address_buffers(design,depth,masters):
    if not masters:raise ValueError("Empty buffer chain")
    old=design['modules']['fifo_async_sram'];top=copy.deepcopy(old)
    macros=[(name,c) for name,c in top['cells'].items() if c['type']==MACRO]
    if len(macros)!=1:raise ValueError('Expected exactly one SRAM')
    macro_name,macro=macros[0];aw=int(log2(depth))
    ids=[]
    for p in top['ports'].values():ids+=p['bits']
    for n in top['netnames'].values():ids+=n['bits']
    for c in top['cells'].values():
        for bits in c['connections'].values():ids+=bits
    next_bit=max(v for v in ids if isinstance(v,int))+1
    added=[]
    for port in ('addr0','addr1'):
        if len(macro['connections'][port])!=8:raise ValueError('Expected 8-bit macro address')
        for bit in range(aw):
            source=macro['connections'][port][bit]
            if not isinstance(source,int):raise ValueError('Active address bit unexpectedly constant')
            current=source
            for stage,master in enumerate(masters):
                name='sram_'+port+'_leaf_'+str(bit)+'_s'+str(stage)
                if name in top['cells'] or name in top['netnames']:raise ValueError('Repair name collision')
                dest=next_bit;next_bit+=1
                top['cells'][name]={'hide_name':0,'type':master,'parameters':{},'attributes':{},'port_directions':{'A':'input','X':'output'},'connections':{'A':[current],'X':[dest]}}
                top['netnames'][name]={'hide_name':0,'bits':[dest],'attributes':{}}
                added.append(dict(instance=name,master=master,port=port,bit=bit,stage=stage,source=current,output=dest))
                current=dest
            macro['connections'][port][bit]=current
    # Every original instance/type/connection is preserved except the two
    # explicitly buffered SRAM address input vectors. No register is resized.
    for name,c in old['cells'].items():
        if name==macro_name:
            revised=copy.deepcopy(top['cells'][name]);revised['connections']['addr0']=copy.deepcopy(c['connections']['addr0']);revised['connections']['addr1']=copy.deepcopy(c['connections']['addr1'])
            if revised!=c:raise ValueError('Unexpected SRAM change')
        elif top['cells'][name]!=c:raise ValueError('Original instance changed')
    if top['ports']!=old['ports']:raise ValueError('Top interface changed')
    if len(added)!=2*aw*len(masters):raise ValueError('Unexpected buffer count')
    return {'creator':'isolated SRAM address leaf-buffer trial','modules':{'fifo_async_sram':top}},added
