"""Bring the walking figures' skin to what the portraits show."""
import cv2,numpy as np,subprocess
G='/home/user/envoy-game/game-SPOILERS/hd/figs/'
def cells(s):
    h=s.shape[0]//2; w=s.shape[1]//4
    for r in range(2):
        for c in range(4): yield r,c,s[r*h:(r+1)*h,c*w:(c+1)*w]
def lab(x): return cv2.cvtColor(x[...,:3].astype(np.float32)/255,cv2.COLOR_BGR2LAB)
def unlab(l): return np.clip(cv2.cvtColor(l.astype(np.float32),cv2.COLOR_LAB2BGR)*255,0,255)
def ramp(x,a,b): return np.clip((x-a)/(b-a),0,1)
def blobs(m,lo,hi):
    n,l,s,_=cv2.connectedComponentsWithStats((m>.45).astype(np.uint8),connectivity=8); k=np.zeros_like(m)
    for i in range(1,n):
        if lo<=s[i,4]<=hi and max(s[i,2],s[i,3])<=2.6*min(s[i,2],s[i,3])+2: k[l==i]=1
    return m*cv2.dilate(k,np.ones((3,3)))
def do(n,kind,head,hands):
    s=cv2.imread(G+n+'.png',-1); out=s.copy()
    for r,c,v in cells(s):
        a=v[...,3]>20; ys=np.nonzero(a.any(1))[0]; y0,y1=ys[0],ys[-1]+1; H=y1-y0; Y=(np.arange(v.shape[0])[:,None]-y0)/H; Y=np.broadcast_to(Y,a.shape)
        L=lab(v); C=np.hypot(L[...,1],L[...,2]); hue=np.degrees(np.arctan2(L[...,2],L[...,1]))
        hd=1-ramp(Y,head,head+.02); hb=ramp(Y,hands[0]-.01,hands[0])*(1-ramp(Y,hands[1],hands[1]+.01))
        if kind=='varr':
            warm=ramp(L[...,2],4,12); crest=ramp(L[...,1],24,31)*ramp(C,34,42)
            m=hd*warm*(1-crest); sk=ramp(L[...,0],44,54)*warm*(1-ramp(C,40,48)); m=np.maximum(m,blobs(hb*sk,6,120))
            m=cv2.GaussianBlur(m.astype(np.float32),(0,0),.5)[...,None]; q=L.copy(); q[...,0]=L[...,0]*.86; q[...,1]=L[...,1]*.12-3; q[...,2]=L[...,2]*.40+5
        else:
            em=ramp(C,46,60)*ramp(L[...,0],42,54); k={'vey':.60,'soot':.62,'man':.76}[kind]
            if kind=='man': sk=ramp(C,18,28); m=hd*sk; m=np.maximum(m,blobs(hb*sk*ramp(L[...,0],34,42),8,260)); em=0
            elif kind=='vey':
                m=hd*(1-em)
                m=np.maximum(m,blobs(hb*ramp(L[...,0],36,44)*(1-ramp(C,34,44))*ramp(C,8,13),10,170)*(1-em))
                if n in('brannoc','concord_citizen'):
                    arm=ramp(Y,.33,.36)*(1-ramp(Y,.74,.77))*ramp(L[...,0],44,50)*ramp(hue,41,47)*ramp(C,14,20); m=np.maximum(m,blobs(arm,25,900) if n=='x' else arm)
            else: m=hd; m=np.maximum(m,blobs(hb*ramp(C,12,17),8,150))
            m=cv2.GaussianBlur(m.astype(np.float32),(0,0),.5)[...,None]; q=L.copy(); q[...,0]=L[...,0]*k; f=.75 if kind!='soot' else .7; q[...,1:]=L[...,1:]*f
        o=v[...,:3]*(1-m)+unlab(q)*m; out[r*v.shape[0]:(r+1)*v.shape[0],c*v.shape[1]:(c+1)*v.shape[1],:3]=np.clip(o,0,255)
    return s,out
J=[(n,'varr',.19,(.36,.62)) for n in ['varr_auctioneer','varr_clerk','varr_envoy','sael','kesh_again']]+[(n,'vey',.33,(.45,.75)) for n in ['brannoc','coss','dren','ime','pell','concord_citizen']]+[('halane','vey',.16,(.4,.6))]+[(n,'soot',.3,(.45,.7)) for n in ['luma','asha','sootwalker_elder','sootwalker_citizen']]+[('moreau','man',.36,(.56,.82))]
if __name__=='__main__':
    R=[]
    for n,k,h,b in J:
        s,o=do(n,k,h,b); np.save('/tmp/work/wren/fig_%s.npy'%n,o); H=s.shape[0]//2
        for z in (s,o):
            fr=np.vstack([z[:96,:288]]); a=fr[...,3:]/255.; c=(fr[...,:3]*a+80*(1-a)).astype(np.uint8); R.append(cv2.resize(c,(576,192)))
        cv2.putText(R[-2],n,(3,14),0,.45,(255,255,255),1)
    while len(R)%6: R.append(np.zeros_like(R[0]))
    A=[np.hstack([R[i],R[i+1]]) for i in range(0,len(R),2)]; 
    cv2.imwrite('/tmp/work/wren/h.png',np.vstack([np.hstack(A[i:i+2]) for i in range(0,len(A)-1,2)]))
