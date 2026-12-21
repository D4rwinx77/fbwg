from PIL import Image
import shutil,sys
src='fbwg/fbwg_full_web_version/assets/atlasses/Temples/forest/TempleAssets.png'
dst='web/assets/atlasses/Temples/forest/TempleAssets.png'
A=Image.open(src).convert('RGBA')
for name,box,f in (('BackGround0000',(260,520,516,776),'cmp/new_bg.png'),('ForeGround0000',(520,520,776,776),'cmp/new_fg.png')):
    t=Image.open(f).convert('RGBA'); assert t.size==(box[2]-box[0],box[3]-box[1])
    A.paste(t,box[:2])
assert A.size==Image.open(src).size
A.save(dst); print('patched',dst,A.size)
