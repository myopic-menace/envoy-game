import cv2,numpy as np
from scipy.ndimage import binary_fill_holes
G='/home/user/envoy-game/game-SPOILERS/hd/'
def cut(room,box,out,poly=None,sc=1.0):
    im=cv2.imread(G+'room/%s.jpg'%room); x0,y0,x1,y1=box; pad=10
    c=im[y0-pad:y1+pad,x0-pad:x1+pad]; m=np.full(c.shape[:2],cv2.GC_BGD,np.uint8)
    if poly is None: m[pad:-pad,pad:-pad]=cv2.GC_PR_FGD
    else:
        p=np.array(poly)-[x0-pad,y0-pad]; cv2.fillPoly(m,[p],cv2.GC_PR_FGD); q=((p-p.mean(0))*.55+p.mean(0)).astype(int); cv2.fillPoly(m,[q],cv2.GC_FGD)
    b=np.zeros((1,65));f=np.zeros((1,65)); cv2.grabCut(c,m,None,b,f,6,cv2.GC_INIT_WITH_MASK)
    a=binary_fill_holes((m==1)|(m==3)).astype(np.uint8); n,l,s,_=cv2.connectedComponentsWithStats(a); a=(l==1+np.argmax(s[1:,4])).astype(np.float32)
    a=cv2.GaussianBlur(a,(0,0),.7)
    o=np.dstack([c,(a*255).astype(np.uint8)]); ys,xs=np.nonzero(a>.1); o=o[ys.min():ys.max()+1,xs.min():xs.max()+1]
    return o
if __name__=='__main__':
    boat=cut('auren_home',(940,322,1002,392),'',[(972,322),(980,325),(996,356),(998,366),(988,376),(958,374),(944,362),(944,354),(966,352),(952,350)])
    bell=cut('sail_loft_room',(84,168,120,226),'',[(100,172),(106,174),(114,196),(119,208),(112,214),(106,224),(98,224),(94,214),(85,208),(92,192),(96,176)])
    for n,o in (('boat',boat),('bell',bell)): print(n,o.shape)
    W=np.zeros((400,900,3),np.uint8)+(150,140,60); W=W.astype(np.uint8); x=0
    for o in (boat,bell):
        o=cv2.resize(o,None,fx=5,fy=5); a=o[...,3:]/255.; h,w=o.shape[:2]; W[:h,x:x+w]=o[...,:3]*a+W[:h,x:x+w]*(1-a); x+=w+20
    r=cv2.imread(G+'room/auren_home.jpg')[310:400,930:1010]; W[:360,x:x+320]=cv2.resize(r,(320,360))
    cv2.imwrite('/tmp/work/wren/h.png',W); np.save('/tmp/work/wren/boat.npy',boat); np.save('/tmp/work/wren/bell.npy',bell)
