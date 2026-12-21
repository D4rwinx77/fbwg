"""
Step 3 - hand-drawn (wobbly) ground edges, like the original Flash game.

Run from the web folder (the one containing
fireboy-and-watergirl-forest-temple.min.js):

    python patch_edges.py                 # patch (default amplitude)
    python patch_edges.py --amp 2.2       # stronger wobble
    python patch_edges.py --amp 0         # straight edges again
    python patch_edges.py --diff          # show what would change, write nothing
    python patch_edges.py --revert        # restore original JS

No dependencies (standard library only).
"""
import os
import sys
import shutil
import hashlib
import difflib

JS = "fireboy-and-watergirl-forest-temple.min.js"
BAK = JS + ".orig"
HOOK_OLD = "b.alphaMask(f,n),this.bmd=b"
HOOK_NEW = "window.__edgeWarp&&window.__edgeWarp(n),b.alphaMask(f,n),this.bmd=b"
MARK = "/*EDGEWARP-BEGIN*/"


def snippet(amp):
    a1, a2 = amp, amp * 0.5
    return MARK + """(function(){
var A1=%s,L1=26,A2=%s,L2=8;
function H(x,y,s){
    var h=(x*374761393+y*668265263+s*2147483647)|0;
    h=(h^(h>>>13))*1274126177|0;
    return ((h^(h>>>16))>>>0)/4294967296;
}
function N(x,y,s){
    var ix=Math.floor(x),iy=Math.floor(y),fx=x-ix,fy=y-iy;
    fx=fx*fx*(3-2*fx);fy=fy*fy*(3-2*fy);
    var a=H(ix,iy,s),b=H(ix+1,iy,s),c=H(ix,iy+1,s),d=H(ix+1,iy+1,s);
    var t=a+(b-a)*fx,u=c+(d-c)*fx;
    return (t+(u-t)*fy)*2-1;
}
window.__edgeWarp=function(bmd){
    if(!(A1>0))return;
    try{
        var w=bmd.width,h=bmd.height,ctx=bmd.ctx;
        var src=ctx.getImageData(0,0,w,h),dst=ctx.createImageData(w,h);
        var s=src.data,o=dst.data,x,y,i,dx,dy,sx,sy,x0,y0,fx,fy,p,q,r,t,k;
        for(y=0;y<h;y++)for(x=0;x<w;x++){
            dx=A1*N(x/L1,y/L1,1)+A2*N(x/L2,y/L2,2);
            dy=A1*N(x/L1,y/L1,3)+A2*N(x/L2,y/L2,4);
            sx=x+dx;sy=y+dy;x0=Math.floor(sx);y0=Math.floor(sy);
            fx=sx-x0;fy=sy-y0;
            if(x0<0)x0=0;if(y0<0)y0=0;
            if(x0>w-2)x0=w-2;if(y0>h-2)y0=h-2;
            p=(y0*w+x0)*4;q=p+4;r=p+w*4;t=r+4;i=(y*w+x)*4;
            for(k=0;k<4;k++){
                o[i+k]=(s[p+k]*(1-fx)+s[q+k]*fx)*(1-fy)
                      +(s[r+k]*(1-fx)+s[t+k]*fx)*fy;
            }
        }
        ctx.putImageData(dst,0,0);
    }catch(e){}
};
})();/*EDGEWARP-END*/
""" % (a1, a2)


def read(path):
    with open(path, encoding="utf-8", errors="surrogateescape", newline="") as f:
        return f.read()


def write(path, content):
    with open(path, "w", encoding="utf-8", errors="surrogateescape", newline="") as f:
        f.write(content)


def main():
    if not os.path.exists(JS):
        sys.exit("Run from the web folder. Not found: " + JS)

    if "--revert" in sys.argv:
        if not os.path.exists(BAK):
            sys.exit("No backup: " + BAK)
        shutil.copyfile(BAK, JS)
        print("Restored original ->", JS)
        return

    amp = 1.6
    if "--amp" in sys.argv:
        try:
            amp = float(sys.argv[sys.argv.index("--amp") + 1])
        except (IndexError, ValueError):
            sys.exit("Usage: python patch_edges.py --amp NUMBER")

    base = read(BAK) if os.path.exists(BAK) else read(JS)
    if MARK in base:
        sys.exit("Backup/source already patched - use --revert first.")

    count = base.count(HOOK_OLD)
    if count != 1:
        sys.exit("Hook not found exactly once (%d). Different game build?" % count)

    new = snippet(amp) + base.replace(HOOK_OLD, HOOK_NEW)

    old_bytes = base.encode("utf-8", "surrogateescape")
    new_bytes = new.encode("utf-8", "surrogateescape")
    print("original  : %d bytes  sha1 %s" %
          (len(old_bytes), hashlib.sha1(old_bytes).hexdigest()[:12]))
    print("patched   : %d bytes  sha1 %s  (+%d)" %
          (len(new_bytes), hashlib.sha1(new_bytes).hexdigest()[:12],
           len(new_bytes) - len(old_bytes)))
    print("amplitude : %.2f px (+ %.2f px fine detail)\n" % (amp, amp * 0.5))
    print("--- change 1: new function added at the top of the file (%d chars)" %
          len(snippet(amp)))
    print("--- change 2: 1 call inserted before the ground filters are applied:")
    for line in difflib.unified_diff(
        [HOOK_OLD], [HOOK_NEW], "before", "after", lineterm="", n=0
    ):
        print("   ", line)

    if "--diff" in sys.argv:
        print("\n--diff: nothing written.")
        return

    if not os.path.exists(BAK):
        shutil.copyfile(JS, BAK)
        print("\nBackup ->", BAK)

    write(JS, new)
    print("Patched ->", JS, "\nUndo with: python patch_edges.py --revert")


if __name__ == "__main__":
    main()
