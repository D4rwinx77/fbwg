from PIL import Image, ImageFilter
import numpy as np, random, sys
random.seed(7)
G='fbwg/GAME/images/'
def seamless(img):
    # make tile seamless using cosine cross-fade with a half-shifted copy
    a=np.array(img.convert('RGB')).astype(float); h,w,_=a.shape
    sh=np.roll(np.roll(a,h//2,0),w//2,1)
    y=np.linspace(0,1,h)[:,None,None]; x=np.linspace(0,1,w)[None,:,None]
    wy=np.sin(np.pi*y)**2; wx=np.sin(np.pi*x)**2
    wgt=(wy*wx)  # 1 in center of original, 0 at borders
    # use original in center, shifted copy near borders
    out=a*wgt+sh*(1-wgt)
    return Image.fromarray(out.clip(0,255).astype('uint8'))
# ---- room background: SWF 1137 (640x480 olive brick), 6x6 brick periods -> 256x256
src=Image.open(G+'1137.png').convert('RGB')
crop=src.crop((40,40,40+150,40+156)).resize((256,256),Image.LANCZOS)
bg=seamless(crop)
# keep average colour/contrast close to the SWF source
bg.save('cmp/new_bg.png')
# ---- ground: plain stone cells from SWF 974 interior + sparse leaf cells (971/977/980)
plain=Image.open(G+'974.png').convert('RGBA').crop((3,3,23,20))
leafs=[Image.open(G+n+'.png').convert('RGBA').crop((2,2,24,21)) for n in ('971','977','980')]
base=Image.new('RGBA',(256,256),(106,100,46,255))
cell=34
def put(t,px,py):
    for ox in (-256,0,256):
        for oy in (-256,0,256):
            x=px+ox;y=py+oy
            if -t.width<x<256 and -t.height<y<256:
                base.alpha_composite(t,(max(x,0),max(y,0)),(max(-x,0),max(-y,0)))
def soft(t):
    # feather alpha so cells blend into each other
    a=t.split()[3].filter(ImageFilter.GaussianBlur(1.6)); t=t.copy(); t.putalpha(a.point(lambda v:int(v*0.9))); return t
cells=[]
for gy in range(8):
    for gx in range(8):
        t=plain.resize((int(plain.width*cell/18),int(plain.height*cell/16)),Image.LANCZOS)
        k=0
        put(soft(t),gx*32-3+random.randint(-2,2),gy*32-3+random.randint(-2,2))
for gy in range(8):
    for gx in range(8):
        if random.random()<0.07:
            t=random.choice(leafs); t=t.resize((int(t.width*1.45),int(t.height*1.45)),Image.LANCZOS)
            put(t,gx*32+random.randint(-2,4),gy*32+random.randint(-2,4))
fg=base.convert('RGB')
import numpy as np
a=np.array(fg).astype(float); m=np.array([106,100,46.]); a=m+(a-m)*0.55   # soften the very contrasty mottling
fg=Image.fromarray(a.clip(0,255).astype('uint8')).filter(ImageFilter.GaussianBlur(0.8))
fg.save('cmp/new_fg.png')
print('ok')
