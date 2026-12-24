"""Black volcanic glass, tileable: shell-shaped chips with ripples running out from where each was struck."""
import numpy as np,cv2
from scipy.spatial import cKDTree
N=1024; r=np.random.default_rng(12)
old=cv2.imread('/home/user/envoy-game/game-SPOILERS/hd/ground/black_glass.jpg'); print(old.shape)
def fbm(o0,seed):
    q=np.random.default_rng(seed); out=np.zeros((N,N),np.float32); a=1.
    for o in range(6):
        k=o0*2**o
        if k>N//2: break
        g=q.random((k,k)).astype(np.float32); g=np.pad(g,((2,2),(2,2)),'wrap'); s=N//k; b=cv2.resize(g,None,fx=s,fy=s,interpolation=cv2.INTER_CUBIC)[2*s:2*s+N,2*s:2*s+N]; out+=a*(b-.5); a*=.5
    return out
yy,xx=np.mgrid[0:N,0:N].astype(np.float32)
def layer(n,warp,seed):
    q=np.random.default_rng(seed); p=q.uniform(0,N,(n,2)); P=np.concatenate([p+(i*N,j*N) for i in(-1,0,1) for j in(-1,0,1)]); X=np.stack([(xx+warp*fbm(8,seed+1)).ravel(),((yy+warp*fbm(8,seed+2))).ravel()],-1)
    d,i=cKDTree(P).query(X,k=2); i0=i[:,0]; c=i0%n; e=(d[:,1]-d[:,0]).reshape(N,N); v=X-P[i0]
    a=q.uniform(0,2*np.pi,n)[c]; R=q.uniform(.5,1.1,n)[c]*N/np.sqrt(n); s=np.stack([np.cos(a),np.sin(a)],-1)*R[:,None]
    rad=np.linalg.norm(v-s,axis=1); slope=(v*np.stack([np.cos(a),np.sin(a)],-1)).sum(1)/R; lit=np.cos(a-2.2)*.5+.5
    rip=np.sin(rad/ (3.2+q.random(n)[c]*3.5)+3*fbm(16,seed+3).ravel()); return e,(slope).reshape(N,N),lit.reshape(N,N),rip.reshape(N,N),(rad/R).reshape(N,N)
e,s,l,rip,rd=layer(95,60,3); e2,s2,l2,rip2,_=layer(520,26,9)
f=fbm(4,40); g=fbm(32,50)
b=.040+.075*np.clip(.5+s*.9,0,1)*l+.022*np.clip(.5+s2,0,1)*l2
b+=.016*rip*np.exp(-((rd-.9)/.5)**2)*(.3+l)+.006*rip2*l2
b*=1+.55*f; b+=.012*g
edge=np.exp(-e/2.6); edge2=np.exp(-e2/1.7)
b*=1-.55*np.exp(-e/9); glint=np.clip(fbm(16,70)*2.4+.25,0,1)
b+=.24*edge*glint*(.25+l)+.09*edge2*glint*l2
hot=np.clip(fbm(8,90)*3-.35,0,1)*edge
b*=1.4
col=np.stack([b*1.20,b*1.03,b*.93],-1); col+=hot[...,None]*np.array((.02,.05,.13)) # a little of the furnace in the cracks
# a very few sharp sparkles
for _ in range(45): x,y=r.integers(0,N,2); cv2.circle(col,(int(x),int(y)),1,tuple(float(v) for v in np.array((.75,.7,.66))*r.uniform(.3,1)),-1,cv2.LINE_AA)
out=np.clip(col*255,0,255).astype(np.uint8); out=cv2.resize(out,(old.shape[1],old.shape[0]),interpolation=cv2.INTER_AREA); cv2.imwrite('/tmp/work/black_glass.jpg',out,[cv2.IMWRITE_JPEG_QUALITY,93]); print(out.mean()/255)
cv2.imwrite('/tmp/work/g.png',np.hstack([out[:700,:700],np.tile(cv2.resize(out,None,fx=.5,fy=.5),(2,2,1))[:700,:700]]))
