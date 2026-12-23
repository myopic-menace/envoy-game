import cv2,numpy as np
G='/home/user/envoy-game/game-SPOILERS/hd/'
k=3; L=np.zeros((800*k,840*k,4),np.uint8); rng=np.random.default_rng(5)
def rope(p,w,b=1.0):
    p=np.array(p,float); d=np.r_[0,np.cumsum(np.hypot(*np.diff(p,axis=0).T))]; n=max(2,int(d[-1]*k)); s=np.linspace(0,d[-1],n); q=np.c_[np.interp(s,d,p[:,0]),np.interp(s,d,p[:,1])]
    cv2.polylines(L,[(q*k).astype(int)],False,(18,30,34,255),int((w+4)*k),cv2.LINE_AA)
    t=np.gradient(q,axis=0); t/=np.hypot(*t.T)[:,None]+1e-6; nn=np.c_[-t[:,1],t[:,0]]
    for i in range(0,n,2):
        tw=.80+.28*np.sin(s[i]/w*2.6)
        for u in np.linspace(-.45,.45,7):
            sh=b*(tw+.12*np.sin(s[i]/w*2.6+u*4))*(1.08-.9*(u+.15)**2*1.6); c=np.clip(np.array([88,150,176])*sh,0,255)
            a=(q[i]+nn[i]*u*w)*k; cv2.circle(L,tuple(a.astype(int)),int(w*k*.09)+1,(*[int(v) for v in c],255),-1)
def lash(a,b,half,turns,w=8):   # turns laid side by side round the spoke from a to b
    a,b=np.array(a,float),np.array(b,float); t=(b-a)/np.hypot(*(b-a)); n=np.array([-t[1],t[0]])
    for i,f in enumerate(np.linspace(0,1,turns)):
        c=a+(b-a)*f; e=rng.uniform(-1.5,1.5); rope([c-n*(half+e)+t*3,c-n*half*.4-t*2,c+n*half*.4-t*2,c+n*(half-e)+t*3],w,.92+.14*(i%2))
# from spoke to spoke
for r,b in ((96,.75),(106,.85),(116,.95)): 
    A=np.radians(np.linspace(118,62,14)); rope(np.c_[460+np.cos(A)*r*1.0,500+np.sin(A)*r],8,b)
for r in (100,110):
    A=np.radians(np.linspace(-62,-2,14)); rope(np.c_[460+np.cos(A)*r,500+np.sin(A)*r],8,.85)
lash((500,560),(541,630),24,9); lash((421,560),(384,626),24,8); lash((497,410),(530,350),23,7)
lash((560,498),(630,498),36,8)
# the knot: a flat boatwright's knot on the hub side
for ph in (0,.8,1.6):
    A=np.linspace(0,2*np.pi,40); rope(np.c_[556+30*np.cos(A+ph)*np.cos(2*A)*1.0,592+22*np.sin(A+ph)],8,1.05)
rope([(552,612),(558,650),(548,690),(556,724)],7,.95); rope([(566,608),(584,640),(588,668)],7,.9)
# the wedge, in at the rim
W=np.array([(300,560),(352,596),(330,664),(268,634)]); W=np.array([(262,592),(348,628),(352,652),(246,650)])
cv2.fillPoly(L,[((W+[0,4])*k).astype(int)],(14,22,26,255),cv2.LINE_AA); cv2.fillPoly(L,[(W*k)],(58,98,142,255),cv2.LINE_AA)
cv2.fillPoly(L,[(np.array([(262,592),(348,628),(344,634),(258,602)])*k)],(92,142,186,255),cv2.LINE_AA)
for y in (612,622,633,643): cv2.line(L,(int((254)*k),y*k),(int(346*k),int((636+(y-612)*.45)*k)),(40,70,106,255),k,cv2.LINE_AA)
o=cv2.resize(L.astype(np.float32),(210,200),interpolation=cv2.INTER_AREA); o[...,:3]*=.92
a=o[...,3]/255.; pm=o[...,:3]*0
b=L.astype(np.float32); b[...,:3]*=b[...,3:]/255; b=cv2.resize(b,(210,200),interpolation=cv2.INTER_AREA); al=np.maximum(b[...,3:]/255,1e-3); b[...,:3]=np.clip(b[...,:3]/al*.9,0,255)
b=b.astype(np.uint8); cv2.imwrite(G+'spr/weir_rope.png',b)
R=cv2.imread(G+'room/hathe_weir_chamber.jpg')[90:290,480:690]; al=b[...,3:]/255.; cv2.imwrite('/tmp/work/wren/h.png',cv2.resize((R*(1-al)+b[...,:3]*al).astype(np.uint8),None,fx=4,fy=4))
