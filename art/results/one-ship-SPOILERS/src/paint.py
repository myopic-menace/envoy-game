# One ship for every picture: takes out the old one and puts the Wren in.
import cv2,numpy as np,sys,os
S='game-SPOILERS/hd/scene/'; O='art/results/one-ship-SPOILERS/src/out/'; os.makedirs(O,exist_ok=True)
FLY=cv2.imread('art/results/one-ship-SPOILERS/src/fly.png',-1); LAND=cv2.imread('game-SPOILERS/hd/spr/ship_wren.png',-1)
def erase(im,poly,off,grow=9):
    h,w=im.shape[:2]; m=np.zeros((h+80,w+80),np.uint8); cv2.fillPoly(m,[np.array(poly,np.int32)+40],255)
    m=cv2.dilate(m,np.ones((grow,grow)))
    big=cv2.copyMakeBorder(im,40,40,40,40,cv2.BORDER_REPLICATE)
    M=np.float32([[1,0,off[0]],[0,1,off[1]]]); src=cv2.warpAffine(big,M,(w+80,h+80),borderMode=cv2.BORDER_REFLECT)
    x,y,bw,bh=cv2.boundingRect(m)
    return cv2.seamlessClone(src,big,m,(x+bw//2,y+bh//2),cv2.NORMAL_CLONE)[40:-40,40:-40]
def heal(im,poly,src,ban=(),grow=9,levels=5,it=6,P=7):
    """Fill a hole from patches of the same picture. src: box to copy from; ban: polygons not to copy from."""
    from scipy.spatial import cKDTree
    h,w=im.shape[:2]; m=np.zeros((h,w),np.uint8); cv2.fillPoly(m,[np.array(poly,np.int32)],255); m=cv2.dilate(m,np.ones((grow,grow)))
    b=np.zeros((h,w),np.uint8)+255; b[src[1]:src[3],src[0]:src[2]]=0
    for q in ban: cv2.fillPoly(b,[np.array(q,np.int32)],255)
    b|=m
    ys,xs=np.nonzero(m); pad=24; x0,x1=max(0,min(xs.min(),src[0])-pad),min(w,max(xs.max(),src[2])+pad); y0,y1=max(0,min(ys.min(),src[1])-pad),min(h,max(ys.max(),src[3])+pad)
    I=im[y0:y1,x0:x1].astype(np.float32); M=m[y0:y1,x0:x1]; B=b[y0:y1,x0:x1]; cur=None; r=P//2
    for lv in range(levels-1,-1,-1):
        s=.5**lv; sz=(max(P*3,round(I.shape[1]*s)),max(P*3,round(I.shape[0]*s)))
        i=cv2.resize(I,sz,interpolation=cv2.INTER_AREA); mm=cv2.resize(M,sz,interpolation=cv2.INTER_AREA)>8; bb=cv2.resize(B,sz,interpolation=cv2.INTER_AREA)>8
        if cur is None: cur=cv2.inpaint(i.astype(np.uint8),mm.astype(np.uint8)*255,5,cv2.INPAINT_TELEA).astype(np.float32)
        else: cur=cv2.resize(cur,sz,interpolation=cv2.INTER_CUBIC)
        cur[~mm]=i[~mm]
        H,W2=mm.shape
        okc=cv2.erode((~bb).astype(np.uint8),np.ones((P,P)),borderValue=0)>0
        need=cv2.dilate(mm.astype(np.uint8),np.ones((P,P)))>0; need[:r]=need[-r:]=False; need[:,:r]=need[:,-r:]=False
        sy,sx=np.nonzero(okc)
        if len(sy)<60: continue
        step=max(1,len(sy)//60000); sy,sx=sy[::step],sx[::step]; ty,tx=np.nonzero(need)
        if lv==0: q=((ty+tx)%2==0); ty,tx=ty[q],tx[q]
        oy,ox=[a.ravel() for a in np.mgrid[-r:r+1,-r:r+1]]
        g=lambda Y,X,A:A[Y[:,None]+oy,X[:,None]+ox].reshape(len(Y),-1)
        S0=g(sy,sx,i); mu=S0.mean(0); 
        U,_,Vt=np.linalg.svd((S0[::max(1,len(S0)//4000)]-mu),full_matrices=False); V=Vt[:14].T
        yw=np.c_[(S0-mu)@V, sy*(18.0/s/8), sx*(4.0/s/8)]
        tr=cKDTree(yw)
        for k in range(it if lv else 2):
            _,nn=tr.query(np.c_[(g(ty,tx,cur)-mu)@V, ty*(18.0/s/8), tx*(4.0/s/8)],eps=.5,workers=-1)
            acc=np.zeros_like(cur); wt=np.zeros((H,W2,1),np.float32)
            for a,bx in zip(oy,ox):
                ww=np.exp(-(a*a+bx*bx)/(2*(1.6 if lv else 1.0)**2)); np.add.at(acc,(ty+a,tx+bx),i[sy[nn]+a,sx[nn]+bx]*ww); np.add.at(wt,(ty+a,tx+bx),ww)
            new=acc/np.maximum(wt,1e-6); cur=np.where((mm[...,None])&(wt>0),new,cur)
    f=cv2.GaussianBlur((M>0).astype(np.float32),(0,0),1.5)[...,None]; f=np.where((M>0)[...,None],1,f)
    out=im.copy(); out[y0:y1,x0:x1]=np.clip(I*(1-f)+cur*f,0,255); return out
def grain(im,poly,box,amp=1.0,sig=10,soft=8):
    """Lays the brushwork of one part of the picture over another that came out too smooth."""
    h,w=im.shape[:2]; d=im[box[1]:box[3],box[0]:box[2]].astype(np.float32); d=d-cv2.GaussianBlur(d,(0,0),sig)
    rng=np.random.default_rng(7); c=min(44,d.shape[0],d.shape[1])//2*2; T=np.zeros((h+2*c,w+2*c,3),np.float32); N=np.zeros((h+2*c,w+2*c,1),np.float32)
    k=np.sin(np.pi*(np.arange(c)+.5)/c)**2; k=(k[:,None]*k)[...,None]
    for y in range(0,h+c,c//2):
        for x in range(0,w+c,c//2):
            v,u=rng.integers(0,d.shape[0]-c+1),rng.integers(0,d.shape[1]-c+1); q=d[v:v+c,u:u+c]
            if rng.random()<.5: q=q[:,::-1]
            T[y:y+c,x:x+c]+=q*k; N[y:y+c,x:x+c]+=k*k
    T=(T/np.sqrt(np.maximum(N,1e-4)))[c:c+h,c:c+w]
    m=np.zeros((h,w),np.float32); cv2.fillPoly(m,[np.array(poly,np.int32)],1); m=cv2.GaussianBlur(m,(0,0),soft)[...,None]
    return np.clip(im+T*m*amp,0,255).astype(np.uint8)
def place(im,sp,cx,cy,width,rot=0,flip=False,tint=(1,1,1),gain=1.0,lift=(0,0,0),haze=0.0,hazec=None,flame=0,fcol=(90,190,255),flen=1.0,fdir=(-.86,.51),shadow=None):
    h,w=im.shape[:2]; s=width/sp.shape[1]; c=(sp.shape[1]/2,sp.shape[0]/2)
    pre=sp.astype(np.float32); a=pre[...,3:]/255
    rgb=pre[...,:3]*np.array(tint)*gain+np.array(lift)
    if hazec is not None: rgb=rgb*(1-haze)+np.array(hazec)*haze
    L=np.dstack([rgb*a,a*255])
    if s<.6: L=cv2.GaussianBlur(L,(0,0),.38/s)
    M=cv2.getRotationMatrix2D(c,rot,1.0); F=np.eye(3)
    if flip: F=np.array([[-1,0,2*c[0]],[0,1,0],[0,0,1.]])
    T=np.array([[s,0,cx-s*c[0]],[0,s,cy-s*c[1]],[0,0,1.]])@np.vstack([M,[0,0,1]])@F
    out=im.astype(np.float32)
    pt=lambda p:(T@np.array([p[0],p[1],1.]))[:2]
    if flame:
        g=np.zeros((h,w),np.float32); yy,xx=np.mgrid[0:h,0:w].astype(np.float32)
        for e in [(98,425),(288,472)]:
            p=pt(e); d=pt((e[0]+100*fdir[0],e[1]+100*fdir[1]))-p; d/=np.linalg.norm(d); 
            u=(xx-p[0])*d[0]+(yy-p[1])*d[1]; v=-(xx-p[0])*d[1]+(yy-p[1])*d[0]; ln=300*s*flen; wd=30*s*(1-.55*np.clip(u/ln,0,1))
            g+=np.exp(-(v/wd)**2)*np.clip(1-u/ln,0,1)**1.6*(u>0)
        g=np.clip(g*flame,0,1)[...,None]
        col=np.array(fcol,np.float32)*(1-g**2)+np.array([225,245,255])*g**2
        out=out+(col-out)*g*.9*(col.mean()>0)
    W=cv2.warpAffine(L,T[:2].astype(np.float32),(w,h),flags=cv2.INTER_AREA if s<1 else cv2.INTER_CUBIC)
    if shadow:
        sx,sy,rx,ry,k=shadow; yy,xx=np.mgrid[0:h,0:w].astype(np.float32); q=np.exp(-(((xx-sx)/rx)**2+((yy-sy)/ry)**2)**1.5)[...,None]; out*=1-q*k
    A=np.clip(W[...,3:]/255,0,1); out=out*(1-A)+W[...,:3]
    return np.clip(out,0,255).astype(np.uint8)
def save(n,im,box): cv2.imwrite(O+n+'.jpg',im,[1,93]); 
R={}
def do(n,f):
    im=cv2.imread(S+n+'.jpg'); R[n]=f(im); save(n,R[n],None)
def title(im):
    im=erase(im,[(890,170),(960,160),(1025,170),(1025,225),(975,245),(890,290),(690,350),(660,345),(660,325),(860,250)],(0,140))
    return place(im,FLY,972,212,104,rot=-22,tint=(1.05,.98,.95),gain=.95,flame=1,fcol=(255,205,140),flen=2.6)
def launch(im):
    im=erase(im,[(850,170),(940,130),(1030,130),(1030,190),(985,215),(930,240),(770,335),(720,335),(720,300),(850,215)],(0,115))
    return place(im,FLY,955,180,205,rot=-18,tint=(1.06,1.0,1.03),flame=1,fcol=(255,235,190),flen=1.8)
def transit(im):
    im=erase(im,[(560,415),(660,395),(690,340),(800,340),(925,430),(930,470),(850,475),(660,450),(400,425),(400,395)],(-60,170))
    return place(im,FLY,790,410,300,rot=-40,tint=(1.0,.85,.78),gain=.85,flame=1,fcol=(245,205,130),flen=1.7)
def kiln(im):
    im=erase(im,[(50,500),(95,435),(190,435),(230,490),(370,560),(360,615),(260,625),(110,625),(50,560)],(-330,-20))
    return place(im,FLY,215,525,250,rot=-14,tint=(.60,.76,.93),gain=.85,flame=.9,fcol=(80,170,255),flen=.9)
def verd(im):
    im=erase(im,[(85,190),(110,170),(250,175),(265,105),(320,100),(370,190),(500,220),(615,330),(620,400),(570,480),(500,520),(440,470),(330,520),(215,480),(230,350),(90,250)],(-420,150))
    im=heal(im,[(240,70),(360,70),(360,175),(240,175)],(130,60,760,190))
    return place(im,FLY,370,300,440,rot=10,flip=False,tint=(.72,.92,.93),gain=.92,flame=.7,fcol=(150,215,255),flen=.8)
def sedge(im):
    im=erase(im,[(890,220),(960,130),(1110,110),(1210,160),(1285,100),(1285,320),(1130,390),(960,400),(890,330)],(300,-20))
    im=heal(im,[(1150,60),(1290,60),(1290,350),(1170,370),(1130,300)],(1000,0,1280,440),[[(860,120),(1150,120),(1150,440),(860,440)]])
    im=grain(im,[(1150,80),(1290,80),(1290,340),(1170,350)],(1130,0,1270,80),.9)
    return place(im,FLY,1090,240,300,rot=30,tint=(1.02,.98,1.02),gain=.96,flame=.8,fcol=(210,230,255),flen=.9)
def halc(im):
    im=heal(im,[(250,365),(285,355),(340,370),(425,430),(425,455),(390,480),(290,480),(250,430)],(100,330,640,520),[[(200,440),(460,440),(460,560),(200,560)],[(440,360),(640,360),(640,520),(440,520)]],5)
    return place(im,LAND,342,432,112,tint=(1.08,1.02,.96),gain=1.05,shadow=(342,478,52,14,.45))
def tess(im):
    im=heal(im,[(1050,415),(1110,390),(1195,385),(1200,425),(1170,450),(1060,465)],(990,330,1280,500),[[(990,470),(1280,470),(1280,500),(990,500)]],5)
    return place(im,FLY,1115,420,96,rot=14,tint=(.8,.88,.95),gain=.9,flame=.9,fcol=(150,200,255),flen=1.0)
def leave(im):
    im=erase(im,[(915,40),(930,10),(995,10),(995,40),(925,75),(870,75),(870,55)],(110,20),5)
    return place(im,FLY,960,36,56,rot=-10,tint=(.75,.72,.7),gain=.8,flame=1,fcol=(120,190,255),flen=2.0)
def oum(im):
    im=heal(im,[(55,430),(180,250),(260,205),(300,205),(350,250),(500,300),(510,335),(490,440),(490,555),(330,570),(210,590),(60,550)],(0,170,760,700),[[(0,570),(230,570),(330,800),(0,800)],[(470,470),(570,470),(570,570),(470,570)]])
    return place(im,LAND,290,410,400,tint=(1.02,.9,.98),gain=.93,shadow=(290,560,230,45,.5))
def home(im):
    P=[(608,378),(645,335),(645,310),(655,295),(728,250),(728,230),(880,215),(985,215),(1110,235),(1190,245),(1262,318),(1278,345),(1215,390),(1230,458),(1150,458),(1130,405),(1010,440),(1000,470),(850,470),(860,410),(745,445),(675,445),(695,395)]
    im=heal(im,P,(540,190,1280,480),[[(480,410),(800,410),(800,620),(480,620)],[(480,190),(700,190),(700,385),(480,385)],[(860,190),(1190,190),(1190,300),(860,300)]])
    im=grain(im,[(630,300),(690,240),(1250,250),(1260,375),(590,378)],(705,178,800,224),1.0)
    im=grain(im,[(600,385),(1250,385),(1220,455),(690,440)],(945,480,1035,560),1.0)
    return place(im,LAND,960,335,330,tint=(.78,.72,.74),gain=.82,shadow=(960,455,235,34,.75))
ALL=dict(title=title,launch=launch,space_transit=transit,kiln_arrival=kiln,verdance_arrival=verd,sedge_arrival=sedge,halcyon_arrival=halc,tessera_arrival=tess,leaving_tessera=leave,oum_arrival=oum,homecoming=home)
if __name__=='__main__':
    for n in sys.argv[1:] or ALL: do(n,ALL[n])
    k=list(R); 
    while len(k)%2: k.append(k[-1])
    for i in range(0,len(k),4):
        q=k[i:i+4]
        cv2.imwrite('art/results/one-ship-SPOILERS/src/s%d.jpg'%(i//4+1),np.vstack([np.hstack([R[q[j]],R[q[j+1]]]) for j in range(0,len(q),2)]))
