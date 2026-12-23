import cv2,numpy as np
D='/home/user/envoy-game/game-SPOILERS/hd/'
src=cv2.imread('/tmp/work/life/outpost_src.jpg'); K=3
x0,y0,w,h=800,0,300,260; big=cv2.resize(src[y0:y0+h,x0:x0+w],None,fx=K,fy=K,interpolation=cv2.INTER_CUBIC)
Y,X=np.mgrid[0:h*K,0:w*K].astype(np.float32)
m=1-np.clip((np.sqrt(((X-465)/267)**2+((Y-371)/243)**2)-.985)*60,0,1)
m*=np.clip((np.abs(X-465)-12)/2,0,1)
C={'sedge':('sedge_arrival',(120,130,700,662)),'oum':('oum_arrival',(660,20,1240,552)),'kiln':('kiln_arrival',(560,0,1160,550)),'halcyon':('halcyon_arrival',(420,110,1060,697)),'gala':('gala_arrival',(610,0,872,240))}
for n,(s,(a,b,c,d)) in C.items():
    v=cv2.resize(cv2.imread(D+'scene/'+s+'.jpg')[b:d,a:c],(540,494),interpolation=cv2.INTER_AREA)
    v=cv2.addWeighted(cv2.GaussianBlur(v,(0,0),1.6),.86,np.full_like(v,225),.14,0) # glass between you and it
    lay=big.copy(); lay[124:124+494,195:195+540]=v
    o=(big*(1-m[...,None])+lay*m[...,None]).astype(np.uint8)
    pts=lambda sx:np.array([[465-sx*(12+238*(1-np.sin(t))),462-178*np.cos(t)] for t in np.linspace(0.02,1.57,60)]).round().astype(int)
    for sx in (1,-1):
        p=pts(sx); cl=o.copy()
        for col,th in (((52,42,36),24),((92,74,60),17)): cv2.polylines(cl,[p],False,col,th,cv2.LINE_AA)
        cv2.polylines(cl,[p[:42]-[0,3]],False,(128,158,182),5,cv2.LINE_AA)
        inside=(((X-465)/270)**2+((Y-371)/246)**2<1)&(np.abs(X-465)>10); o=np.where(inside[...,None],cl,o)
    im=src.copy(); small=cv2.resize(o,(w,h),interpolation=cv2.INTER_AREA); ms=cv2.resize(np.clip(m*3,0,1),(w,h))[...,None]>0.02
    im[y0:y0+h,x0:x0+w]=np.where(ms,small,src[y0:y0+h,x0:x0+w]); cv2.imwrite(D+f'room/outpost_{n}.jpg',im,[1,92]); cv2.imwrite(f'/tmp/work/w_{n}.png',cv2.resize(im[0:260,800:1100],None,fx=2,fy=2))
