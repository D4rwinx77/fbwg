import os
import re, os, math
from swflib import *
GAME=os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),"GAME")
def shape_info(sid):
    s=open(f'{GAME}/shapes/{sid}.svg').read()
    w=float(re.search(r'width="([\d.\-]+)px"',s).group(1)); h=float(re.search(r'height="([\d.\-]+)px"',s).group(1))
    m=re.search(r'<g transform="matrix\(([^)]*)\)"',s)
    a=[float(x) for x in m.group(1).split(',')]
    return w,h,a  # a = matrix a,b,c,d,tx,ty
def shape_bounds(sid):
    w,h,a=shape_info(sid); return (-a[4],-a[5],w-a[4],h-a[5])
def compose(m,n):  # apply n then m ; matrices (sx,sy,r0,r1,tx,ty): x'=sx*x+r1*y+tx ; y'=r0*x+sy*y+ty
    sx,sy,r0,r1,tx,ty=m; nsx,nsy,nr0,nr1,ntx,nty=n
    return (sx*nsx+r1*nr0, r0*nr1+sy*nsy, r0*nsx+sy*nr0, sx*nr1+r1*nsy, sx*ntx+r1*nty+tx, r0*ntx+sy*nty+ty)
def apply(m,x,y): return (m[0]*x+m[3]*y+m[4], m[2]*x+m[1]*y+m[5])
def displaylists(sid):
    fc,a,e=sprites[sid]; dl={}; frames=[]
    for code,q,ln in tags(body,a,e):
        if code in(26,70):
            d=parse_place(body,q,code)
            cur=dl.get(d['depth'],{'cid':None,'m':(1,1,0,0,0,0),'name':None})
            if d['move']:
                if d['cid'] is not None: cur=dict(cur,cid=d['cid'])
            else: cur={'cid':d['cid'],'m':(1,1,0,0,0,0),'name':None}
            if d['m']: cur=dict(cur,m=d['m'])
            if d['name']: cur=dict(cur,name=d['name'])
            dl[d['depth']]=cur
        elif code==28: dl.pop(struct.unpack_from('<H',body,q+0)[0] if False else struct.unpack_from('<H',body,q)[0],None)
        elif code==1: frames.append({k:dict(v) for k,v in dl.items()})
    if not frames or len(frames)<fc: frames.append({k:dict(v) for k,v in dl.items()})
    return frames
def char_bounds(cid,frame=None):
    pts=[]
    if cid in sprites:
        fr=displaylists(cid)
        sel=fr if frame is None else [fr[min(frame,len(fr)-1)]]
        for f in sel:
            for d in f.values():
                b=char_bounds(d['cid'])
                if not b: continue
                for x,y in((b[0],b[1]),(b[2],b[1]),(b[0],b[3]),(b[2],b[3])): pts.append(apply(d['m'],x,y))
    elif os.path.exists(f'{GAME}/shapes/{cid}.svg'):
        b=shape_bounds(cid); return b
    else: return None
    if not pts: return None
    xs=[p[0] for p in pts]; ys=[p[1] for p in pts]; return (min(xs),min(ys),max(xs),max(ys))
if __name__=='__main__':
    from PIL import Image
    for sid,d in [(1020,'DefineSprite_1020'),(1047,'DefineSprite_1047'),(1021,'DefineSprite_1021'),(1057,'DefineSprite_1057'),(1042,'DefineSprite_1042'),(1048,'DefineSprite_1048')]:
        b=char_bounds(sid); png=Image.open(f'{GAME}/sprites/{d}/1.png').size
        print(sid,[round(x,2) for x in b],'size',round(b[2]-b[0],2),round(b[3]-b[1],2),'png',png)
