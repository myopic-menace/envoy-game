
import sys,cv2,numpy as np
def paint(a,r=2,sat=1.18,con=1.12,gam=.95,vig=0,grain=1.6,keep=.45):
    a=a.astype(np.float32); p=a[...,:3]
    # anisotropy-free Kuwahara: brush-like flattening, blended with the original
    k=2*r+1; best=None; bv=None; g=p.mean(-1); H,W=g.shape
    m=cv2.boxFilter(p,-1,(r+1,r+1),anchor=(0,0),borderType=cv2.BORDER_REFLECT); gm=cv2.boxFilter(g,-1,(r+1,r+1),anchor=(0,0)); g2=cv2.boxFilter(g*g,-1,(r+1,r+1),anchor=(0,0)); v=g2-gm*gm
    for dx,dy in((0,0),(r,0),(0,r),(r,r)):
        M=np.float32([[1,0,dx],[0,1,dy]]); mm=cv2.warpAffine(m,M,(W,H),borderMode=cv2.BORDER_REPLICATE); vv=cv2.warpAffine(v,M,(W,H),borderMode=cv2.BORDER_REPLICATE)
        if best is None: best,bv=mm.copy(),vv.copy()
        else: q=vv<bv; best[q]=mm[q]; bv[q]=vv[q]
    p=best*(1-keep)+p*keep; p=p+.55*(p-cv2.GaussianBlur(p,(0,0),1.6))
    x=np.clip(p/255,0,1)**gam; L=x.mean(-1,keepdims=True); x=L+(x-L)*sat; x=np.clip(x,0,1); s=x*x*(3-2*x); x=x*(1-(con-1)*3)+s*(con-1)*3
    if vig: yy,xx=np.mgrid[0:H,0:W]; d=((xx/W-.5)**2+(yy/H-.5)**2)*2; x=x*(1-vig*d)[...,None]
    rng=np.random.default_rng(1); n=cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),.8); return np.clip(x*255+grain*n[...,None]*2,0,255).astype(np.uint8)
if __name__=='__main__':
    src,dst,kind=sys.argv[1:4]; a=cv2.imread(src); 
    if kind=='face': a=paint(a,2,1.25,1.05,.78); a=cv2.resize(a,(352,352),interpolation=cv2.INTER_AREA)
    elif kind=='room': a=paint(a,2,1.22,1.12,1.0,.25)
    else: a=paint(a,2,1.15,1.10,.92,.2)
    cv2.imwrite(dst,a,[cv2.IMWRITE_JPEG_QUALITY,92]); print(dst,a.shape)
