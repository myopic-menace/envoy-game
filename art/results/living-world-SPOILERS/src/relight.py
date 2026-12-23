import cv2,numpy as np,glob,os
D='/home/user/envoy-game/game-SPOILERS/hd/figs/'; ch=[]
SKIP=('wick','ck_','wk_','tug_','hadal_','went_','lumen_','quill.png')
for f in sorted(glob.glob('/tmp/work/figs0/*.png')):
    n=os.path.basename(f)
    if any(n.startswith(s) for s in SKIP): continue
    im=cv2.imread(f,cv2.IMREAD_UNCHANGED).astype(np.float32)/255; a=im[...,3]; c=im[...,:3]; w=a>.6; Y=c@np.array([.114,.587,.299],np.float32); lum=float(Y[w].mean())
    # lift: open the shadows of the dark ones, leave the light ones alone
    t=np.clip((.36-lum)/.20,0,1); g=1-.34*t; Y2=np.power(np.clip(Y,1e-4,1),g); k=np.clip(Y2/np.maximum(Y,1e-3),1,2.2)[...,None]; o=c*k; m=o.mean(2,keepdims=True); o=m+(o-m)*(1+.18*t)
    # a soft light from the upper left along the outline
    sh=np.zeros_like(a); sh[1:,1:]=a[:-1,:-1]; sh2=np.zeros_like(a); sh2[2:,1:]=a[:-2,:-1]; rim=np.clip(a-.6*sh-.4*sh2,0,1)*a; rim=cv2.GaussianBlur(rim,(0,0),.6); o=o+rim[...,None]*np.array([.62,.76,.86],np.float32)*(.42+.22*t)*(.35+Y2[...,None])
    out=np.dstack([np.clip(o,0,1),a]); cv2.imwrite(D+n,np.round(out*255).astype(np.uint8)); ch.append((round(lum,2),n))
print(len(ch),sorted(ch)[:12])
