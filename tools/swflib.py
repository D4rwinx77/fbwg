import os
import zlib, struct, sys
data=open(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),'mygame.swf'),'rb').read()
assert data[:3]==b'CWS'
body=zlib.decompress(data[8:])
class BR:
    def __init__(s,b,p): s.b=b; s.p=p; s.bit=0
    def bits(s,n):
        v=0
        for _ in range(n):
            byte=s.b[s.p]; v=(v<<1)|((byte>>(7-s.bit))&1); s.bit+=1
            if s.bit==8: s.bit=0; s.p+=1
        return v
    def sbits(s,n):
        v=s.bits(n)
        return v-(1<<n) if n and v>>(n-1) else v
    def align(s):
        if s.bit: s.bit=0; s.p+=1
def rect_end(b,p):
    r=BR(b,p); n=r.bits(5); [r.bits(n) for _ in range(4)]; r.align(); return r.p
def matrix(b,p):
    r=BR(b,p); sx=sy=1.0; r0=r1=0.0
    if r.bits(1):
        n=r.bits(5); sx=r.sbits(n)/65536; sy=r.sbits(n)/65536
    if r.bits(1):
        n=r.bits(5); r0=r.sbits(n)/65536; r1=r.sbits(n)/65536
    n=r.bits(5); tx=r.sbits(n)/20; ty=r.sbits(n)/20
    r.align(); return (sx,sy,r0,r1,tx,ty),r.p
def cxform(b,p):
    r=BR(b,p); has_add=r.bits(1); has_mul=r.bits(1); n=r.bits(4)
    if has_mul: [r.bits(n) for _ in range(4)] if False else None
    k=4
    if has_mul:
        for _ in range(4): r.sbits(n)
    if has_add:
        for _ in range(4): r.sbits(n)
    r.align(); return r.p
def tags(b,p,end):
    while p<end:
        h=struct.unpack_from('<H',b,p)[0]; p+=2
        code=h>>6; ln=h&0x3f
        if ln==0x3f: ln=struct.unpack_from('<I',b,p)[0]; p+=4
        yield code,p,ln
        p+=ln
        if code==0 and False: return
def cstr(b,p):
    e=b.index(b'\0',p); return b[p:e].decode('utf8','replace'),e+1
def parse_place(b,p,code):
    fl=b[p]; p+=1; fl2=0
    if code==70: fl2=b[p]; p+=1
    depth=struct.unpack_from('<H',b,p)[0]; p+=2
    if code==70 and (fl2&0x08 or (fl2&0x10 and fl&0x02)): _,p=cstr(b,p)
    cid=None; m=None; name=None
    if fl&0x02: cid=struct.unpack_from('<H',b,p)[0]; p+=2
    if fl&0x04: m,p=matrix(b,p)
    if fl&0x08: p=cxform(b,p)
    if fl&0x10: p+=2
    if fl&0x20: name,p=cstr(b,p)
    return dict(depth=depth,cid=cid,m=m,name=name,move=bool(fl&1))
p=rect_end(body,0)+4
sprites={}
for code,q,ln in tags(body,p,len(body)):
    if code==39:
        sid,fc=struct.unpack_from('<HH',body,q)
        sprites[sid]=(fc,q+4,q+ln)
def children(sid):
    fc,a,e=sprites[sid]; out=[]; frame=1
    for code,q,ln in tags(body,a,e):
        if code==1: frame+=1
        elif code in(26,70):
            d=parse_place(body,q,code); d['frame']=frame; out.append(d)
    return fc,out
