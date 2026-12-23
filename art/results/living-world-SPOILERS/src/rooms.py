import cv2,numpy as np,glob,os
R='/home/user/envoy-game/game-SPOILERS/hd/room/'
os.makedirs('/tmp/work/life/dbg',exist_ok=True); fs=sorted(glob.glob(R+'*.jpg')); th=[]
def warm(im):
    b,g,r=[im[...,i] for i in range(3)]; mx=np.maximum(np.maximum(r,g),b); mn=np.minimum(np.minimum(r,g),b); s=(mx-mn)/(mx+1e-3); V=r*.5+g*.4+b*.1
    loc=V-cv2.GaussianBlur(V,(0,0),22)
    m=(r>.88)&(g>.52)&(r>=g)&(g>=b)&(loc>.17)&(s>.10); hot=(r>.86)&(g>.28)&(g<.75)&(b<.32)&(s>.62)&(loc>.10) # lamp core or flame
    return m|hot
for f in fs:
    n=os.path.basename(f)[:-4]; im=cv2.resize(cv2.imread(f),(576,384),interpolation=cv2.INTER_AREA).astype(np.float32)/255; m=warm(im).astype(np.uint8); m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((2,2),np.uint8)); c,l,st,ce=cv2.connectedComponentsWithStats(m); k=np.zeros_like(m)
    for i in range(1,c):
        if 7<=st[i,4]<=2600: k[l==i]=1
    o=(im*255*.55).astype(np.uint8); o[k>0]=(0,255,255); cv2.putText(o,n,(6,378),0,.5,(255,255,255),1); th.append(cv2.resize(o,(384,256),interpolation=cv2.INTER_AREA))
for p in range(0,len(th),25):
    q=th[p:p+25]; q+= [np.zeros_like(q[0])]*(25-len(q)); cv2.imwrite(f'/tmp/work/life/dbg/r{p//25}.jpg',np.vstack([np.hstack(q[i:i+5]) for i in range(0,25,5)]))
print(len(fs))
