"""Resolve mapped register Q drivers and preserve vector bit ordering."""
from math import log2
MACRO='sky130_sram_1kbyte_1rw1r_32x256_8'
def resolve(design,depth):
    top=design['modules']['fifo_async_sram'];cells=top['cells'];pw=int(log2(depth))+1
    macros=[(n,c) for n,c in cells.items() if c['type']==MACRO]
    if len(macros)!=1:raise ValueError('Expected one SRAM macro')
    drivers={}
    for name,c in cells.items():
        conn=c['connections']
        if {'D','Q','CLK'}.issubset(conn) and len(conn['Q'])==1:
            drivers.setdefault(conn['Q'][0],[]).append((name,c))
    def regs(net,width,clock):
        bits=top['netnames'][net]['bits']
        if len(bits)!=width:raise ValueError('Unexpected width: '+net)
        result=[]
        for bit in bits:
            matches=drivers.get(bit,[])
            if len(matches)!=1:raise ValueError('Expected one register Q driver: '+net)
            name,c=matches[0]
            if c['connections']['CLK']!=top['ports'][clock]['bits']:raise ValueError('Wrong register clock: '+name)
            result.append({'name':name,'Q':name+'/Q','D':name+'/D','master':c['type']})
        return result
    return dict(macro=macros[0][0],pw=pw,
        wr_publish=regs('wr_publish_gray',pw,'wr_clk'),
        rd_consume=regs('rd_consume_gray',pw,'rd_clk'),
        wr_sync1=regs('wr_gray_sync1',pw,'rd_clk'),wr_sync2=regs('wr_gray_sync2',pw,'rd_clk'),
        rd_sync1=regs('rd_gray_sync1',pw,'wr_clk'),rd_sync2=regs('rd_gray_sync2',pw,'wr_clk'),
        capture=regs('out_data',32,'rd_clk'))

def word(s):
    s=str(s)
    if any(c in s for c in '{}\n\r'):raise ValueError('Unsupported Tcl literal')
    return '{'+s+'}'
