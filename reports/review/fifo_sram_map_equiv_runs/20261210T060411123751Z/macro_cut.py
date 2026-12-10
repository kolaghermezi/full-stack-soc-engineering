"""Expose a common arbitrary SRAM response and observe every SRAM input."""
import copy
MACRO='sky130_sram_1kbyte_1rw1r_32x256_8'
INPUTS={'addr0','addr1','clk0','clk1','csb0','csb1','din0','web0','wmask0'}
OUTPUTS={'dout0','dout1'}

def cut_macro(design):
    top=copy.deepcopy(design['modules']['fifo_async_sram'])
    macros=[(n,c) for n,c in top['cells'].items() if c['type']==MACRO]
    if len(macros)!=1:raise ValueError('Expected exactly one SRAM macro')
    name,cell=macros[0]
    if set(cell['connections'])!=INPUTS|OUTPUTS:raise ValueError('Unexpected SRAM pin set')
    for port,bits in cell['connections'].items():
        direction=cell['port_directions'][port]
        if (port in INPUTS and direction!='input') or (port in OUTPUTS and direction!='output'):
            raise ValueError('Unexpected SRAM pin direction')
        exposed='equiv_macro_'+port
        if exposed in top['ports']:raise ValueError('Equivalence port collision')
        if port in OUTPUTS and not all(isinstance(b,int) for b in bits):raise ValueError('Non-net SRAM output')
        top['ports'][exposed]={'direction':'input' if port in OUTPUTS else 'output','bits':list(bits)}
        top['netnames'][exposed]={'hide_name':0,'bits':list(bits),'attributes':{}}
    del top['cells'][name]
    return {'creator':'SRAM interface cut for controller mapping equivalence','modules':{'fifo_async_sram':top}}
