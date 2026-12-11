import os,sys
from PIL import Image
src,out=sys.argv[1],sys.argv[2]
for root,_,files in os.walk(src):
    for fn in files:
        p=os.path.join(root,fn); rel=os.path.relpath(p,src)
        if not fn.endswith('.webp'): continue
        o=os.path.join(out,rel[:-5]); os.makedirs(os.path.dirname(o),exist_ok=True)
        im=Image.open(p); im.load()
        if o.endswith('.jpg'):
            im.convert('RGB').save(o,quality=92,subsampling=0,optimize=True)
        else:
            im.save(o,optimize=True)
