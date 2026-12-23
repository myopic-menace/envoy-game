import cv2,numpy as np
S='game-SPOILERS/hd/scene/'
for n in ['sedge_source','sedge_source_c','sedge_source_m']:
    im=cv2.imread(S+n+'.jpg'); f=im.astype(np.float32)/255; h,w=im.shape[:2]
    hsv=cv2.cvtColor(im,cv2.COLOR_BGR2HSV).astype(np.float32); H,Sa,V=cv2.split(hsv)
    lab=cv2.cvtColor(im,cv2.COLOR_BGR2LAB).astype(np.float32); L=lab[...,0]/255
    yy,xx=np.mgrid[0:h,0:w].astype(np.float32)
    g=np.clip(1-np.abs(H-36)/20,0,1)*np.clip((Sa-45)/50,0,1)            # moss, grass and heather
    up=cv2.GaussianBlur(L,(0,0),2)-np.roll(cv2.GaussianBlur(L,(0,0),2),-7,0)  # tops of things
    top=np.clip(up*7,0,1)
    hill=np.clip((430-yy)/200,0,1)
    k=np.clip(g*1.25*(.35+1.1*L)+top*.55*(V>70)*(Sa<150)*np.clip((yy-60)/100,0,1)+hill*.42*np.clip((L-.2)*2,0,1)*(Sa<120),0,1)
    warm=np.clip((V-200)/40,0,1)*(Sa>90)*(H<30); k*=1-warm
    k=cv2.GaussianBlur(k,(0,0),1.1)
    lum=np.clip(.52+.62*L+.25*up,0,1)
    snow=np.dstack([np.clip(lum*1.03,0,1),np.clip(lum*.965,0,1),np.clip(lum*.94,0,1)])
    base=f*(1-.18*g[...,None])
    o=base*(1-k[...,None])+snow*k[...,None]
    rng=np.random.default_rng(3); fl=np.zeros((h,w),np.float32)
    for r,nn,a in [(1,900,.55),(2,260,.6),(3,70,.5)]:
        for x,y in zip(rng.integers(0,w,nn),rng.integers(0,h,nn)): cv2.circle(fl,(int(x),int(y)),r,a,-1,cv2.LINE_AA)
    fl=cv2.GaussianBlur(fl,(0,0),1.1)[...,None]; o=o*(1-fl)+fl*np.array([1,.98,.96])
    cv2.imwrite('art/results/one-ship-SPOILERS/src/out/'+n+'.jpg',np.clip(o*255,0,255).astype(np.uint8),[1,93])
