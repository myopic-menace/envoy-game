import cv2,numpy as np,sys
sys.path.insert(0,'/tmp/work/wren'); sys.argv=['x']
from paint import heal,grain
G='/home/user/envoy-game/game-SPOILERS/hd/'
def poly(room,pts):
    im=cv2.imread(G+'room/%s.jpg'%room); k=8; p=np.array(pts,float); x0,y0=np.floor(p.min(0)).astype(int)-2; x1,y1=np.ceil(p.max(0)).astype(int)+2
    m=np.zeros(((y1-y0)*k,(x1-x0)*k),np.uint8); cv2.fillPoly(m,[((p-[x0,y0])*k).astype(int)],255); m=cv2.resize(m,(x1-x0,y1-y0),interpolation=cv2.INTER_AREA)
    return np.dstack([im[y0:y1,x0:x1],m])
boat=poly('auren_home',[(981,303),(984,303),(985.5,308),(994,326),(1003,345),(1000,347.5),(1005.5,349),(1006,352),(1003,357),(996,363.5),(985,365),(973,363.5),(964,356.5),(959.5,348.5),(960,346.5),(967,345.5),(962,343),(970,327),(980,309)])
def under(o,g=.8):   # the light of the sea on it
    o=o.astype(np.float32); o[...,:3]=o[...,:3]*np.array([1.05,.92,.62])*g+np.array([30,22,0]); return np.clip(o,0,255).astype(np.uint8)
def lay(W,o,x,y,rot=0,s=1.0):
    h,w=o.shape[:2]; c=cv2.getRotationMatrix2D((w/2,h/2),rot,s); d=int(np.hypot(w,h)*s)+4; c[:,2]+=d/2-np.array([w/2,h/2])
    p=o.astype(np.float32); p[...,:3]*=p[...,3:]/255; p=cv2.warpAffine(p,c,(d,d)); X,Y=int(x-d/2),int(y-d/2); H,Q=W.shape[:2]; p=p[max(0,-Y):min(d,H-Y),max(0,-X):min(d,Q-X)]; v=W[max(0,Y):Y+d,max(0,X):X+d]; a=p[...,3:]/255
    v[...,:3]=p[...,:3]+v[...,:3]*(1-a); v[...,3:]=255*(1-(1-a)*(1-v[...,3:]/255))
bell=np.load('/tmp/work/wren/bell.npy')
# shells: small fans, drawn
def shell(col,seed):
    k=8; z=np.zeros((18*k,20*k,4),np.uint8); c=np.array(col); cen=(10*k,15*k)
    for i,a in enumerate(np.linspace(200,340,8)):
        r=np.radians(a); tip=(int(cen[0]+np.cos(r)*8.5*k),int(cen[1]+np.sin(r)*11*k)); shade=.72+.28*(i%2)
        cv2.line(z,cen,tip,(*[int(v*shade) for v in c],255),int(3.4*k)); cv2.circle(z,tip,int(1.6*k),(*[int(v*shade) for v in c],255),-1)
    cv2.circle(z,cen,int(1.9*k),(*[int(v*.8) for v in c],255),-1); return cv2.resize(z,(20,18),interpolation=cv2.INTER_AREA)
# the presents, in a ring of shells: 144 x 100 room pixels
W=np.zeros((112,160,4),np.float32)
yy,xx=np.mgrid[0:112,0:160].astype(np.float32)
for (cx,cy,rx,ry) in [(62,58,26,7),(110,64,34,6)]: 
    g=np.exp(-(((xx-cx)/rx)**2+((yy-cy)/ry)**2)*1.2)*120; W[...,3]=np.maximum(W[...,3],g)
W[...,:3]=(60,45,18)
cols=[(190,205,235),(160,175,235),(215,225,240),(175,200,225)]
P=[(80+60*np.cos(t),58+38*np.sin(t),t) for t in np.linspace(0,2*np.pi,15)[:-1]]
for i,(x,y,t) in enumerate(sorted(P,key=lambda q:q[1])): lay(W,under(shell(cols[i%4],i),.86),x,y,rot=np.degrees(t)*.4+i*37%50-25,s=.95)
lay(W,under(boat),60,38)
for i,x in enumerate((94,110,126)): lay(W,under(bell),x,52+(i%2),rot=(-6,3,8)[i],s=.62)
cv2.imwrite(G+'spr/sea_presents.png',np.clip(W,0,255).astype(np.uint8))
f=cv2.imread(G+'spr/k_feather.png',-1); F=np.zeros((60,60,4),np.float32); lay(F,under(f,.95),30,30,rot=20,s=.95); cv2.imwrite(G+'spr/sea_feather.png',np.clip(F,0,255).astype(np.uint8))
# the bell's line, going up out of sight
h=420; L=np.zeros((h,28,4),np.float32); k=4; T=np.zeros((h*k,28*k,4),np.uint8)
for y in range(0,(h-22)*k,2):
    s=.72+.28*np.sin(y/ (k*2.2)); cv2.line(T,(14*k-int(1.8*k),y),(14*k+int(1.8*k),y+int(1.5*k)),(int(120*s),int(150*s),int(150*s),255),2)
cv2.rectangle(T,(9*k,(h-26)*k),(19*k,(h-8)*k),(70,75,60,255),-1,cv2.LINE_AA); cv2.rectangle(T,(9*k,(h-24)*k),(19*k,(h-21)*k),(90,150,170,255),-1); cv2.circle(T,(14*k,(h-30)*k),int(3.4*k),(120,230,255,255),-1,cv2.LINE_AA)
L=cv2.resize(T,(28,h),interpolation=cv2.INTER_AREA).astype(np.float32); L[...,3]*=np.clip(np.arange(h)/170.,0,1)[:,None]
cv2.imwrite(G+'spr/bell_line.png',np.clip(L,0,255).astype(np.uint8))
# lot nine: an empty case; what was in it is laid in on its own
im=cv2.imread(G+'room/v_market.jpg'); c=im.copy()
x=lambda u:880+u/590*250
y=lambda v:310+(v-250)/540*160
box=[(x(140),y(412)),(x(385),y(412)),(x(388),y(560)),(x(365),y(582)),(x(155),y(582)),(x(138),y(560))]
m=np.zeros(im.shape[:2],np.uint8); cv2.fillPoly(m,[np.array(box).astype(int)],255); mm=cv2.GaussianBlur(m,(0,0),1.2)[...,None]/255.
Y=np.mgrid[0:768,0:1152][0].astype(np.float32); t=np.clip((Y-y(412))/(y(582)-y(412)),0,1)[...,None]
vel=np.array([78,48,30])*(1.25-.5*t); rng=np.random.default_rng(2); vel=vel+rng.normal(0,3,im.shape[:2])[...,None]
X=np.mgrid[0:768,0:1152][1].astype(np.float32); sp=np.exp(-(((X-x(262))/26)**2+((Y-y(500))/11)**2))[...,None]; vel=vel+sp*np.array([110,95,80])
c=c*(1-mm)+vel*mm; cv2.imwrite(G+'room/v_market.jpg',np.clip(c,0,255).astype(np.uint8),[1,93])
print('case centre tiles',x(262)/48,y(500)/48)
s=cv2.imread(G+'spr/k_shard.png',-1); s=cv2.resize(s,(26,26),interpolation=cv2.INTER_AREA); print(s.shape); cv2.imwrite(G+'spr/lot_nine.png',s)
# the long hall: the table a little further from the shelf, so that you can get to the books
from paint import erase
b=cv2.imread(G+'room/brink_common.jpg'); d=62
F=[(382,250),(465,250),(470,300),(545,300),(548,258),(618,258),(622,300),(698,300),(700,248),(772,248),(790,305),(850,320),(912,318),(918,430),(900,490),(830,498),(800,500),(600,532),(490,530),(360,498),(262,495),(240,420),(240,320),(320,312),(380,300)]
k=np.zeros(b.shape[:2],np.float32); cv2.fillPoly(k,[np.array([(376,240),(474,240),(478,306),(542,306),(542,248),(626,248),(630,306),(692,306),(692,238),(780,238),(784,308),(860,308),(925,308),(925,395),(225,395),(225,310),(330,306),(374,306)])],1); k=cv2.GaussianBlur(k,(0,0),4)[...,None]
s=np.roll(b,-292,0).astype(np.float32); lo=lambda z:cv2.GaussianBlur(z,(0,0),40); s=s+(np.array([lo(b.astype(np.float32))[330,190]])-np.array([s[300:380,480:640].reshape(-1,3).mean(0)]))*.5
e=b*(1-k)+s*k
m=np.zeros(b.shape[:2],np.float32); cv2.fillPoly(m,[np.array(F)+[0,d]],1); m=cv2.GaussianBlur(cv2.erode(m,np.ones((5,5))),(0,0),4)[...,None]
q=e*(1-m)+np.roll(b,d,0)*m
cv2.imwrite('/tmp/work/wren/bc.jpg',np.clip(q,0,255).astype(np.uint8),[1,94])

s=cv2.imread(G+'spr/boat_small.png',-1); s=cv2.resize(s,None,fx=.27,fy=.27,interpolation=cv2.INTER_AREA); s[...,:3]=(s[...,:3]*np.array([.6,.72,.7])).astype(np.uint8); F=np.zeros((60,64,4),np.float32); lay(F,s,32,30,rot=62); cv2.imwrite(G+'spr/pond_boat.png',np.clip(F,0,255).astype(np.uint8))
