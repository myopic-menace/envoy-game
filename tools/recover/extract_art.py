import os,re,sys,collections
src,out=sys.argv[1],sys.argv[2]
stats=collections.Counter(); sizes=collections.Counter()
for root,_,files in os.walk(src):
    if '.godot' in root: continue
    for fn in files:
        if not fn.endswith('.import'): continue
        imp=open(os.path.join(root,fn),encoding='utf-8',errors='replace').read()
        m=re.search(r'path(?:\.\w+)?="res://(\.godot/imported/[^"]+)"',imp)
        if not m: stats['nopath']+=1; continue
        d=open(os.path.join(src,m.group(1)),'rb').read()
        rel=os.path.relpath(os.path.join(root,fn[:-7]),src)
        o=os.path.join(out,rel); os.makedirs(os.path.dirname(o),exist_ok=True)
        if m.group(1).endswith('.ctex'):
            i=d.find(b'RIFF')
            if i<0: stats['ctex-noriff']+=1; print('noriff',rel); continue
            n=int.from_bytes(d[i+4:i+8],'little')+8
            w=d[i:i+n]; kind=w[12:16]
            stats['webp-'+kind.decode()]+=1; sizes['webp']+=n
            open(o+'.webp','wb').write(w)
        else:
            stats[m.group(1).rsplit('.',1)[1]]+=1
            open(o+'.godotres','wb').write(d); sizes['other']+=len(d)
print(stats,sizes)
