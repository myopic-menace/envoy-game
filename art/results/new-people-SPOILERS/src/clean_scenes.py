import cv2,numpy as np
D='/home/user/envoy-game/game-SPOILERS/hd/scene/'
def heal(im,boxes,allm,dyr,dxr,ring=5,tile=None,keep=(),calm=0.0):
    """fill each box with the best-matching patch nearby, tile by tile from the top"""
    todo=allm.copy(); ban=todo.copy()
    for b in keep: ban[b[1]:b[3],b[0]:b[2]]=1
    for (x0,y0,x1,y1) in boxes:
        ys=list(range(y0,y1,tile or (y1-y0))); 
        for ya in ys:
            yb=min(y1,ya+(tile or 9999))
            X0,X1,Y0,Y1=x0-ring,x1+ring,ya-ring,yb+ring
            m=todo[Y0:Y1,X0:X1]>0
            if not m.any(): continue
            tgt=im[Y0:Y1,X0:X1].astype(np.float32); known=~m
            w=known.astype(np.float32); best=(1e18,None)
            for dy in dyr:
                for dx in dxr:
                    if Y0+dy<0 or X0+dx<0 or Y1+dy>im.shape[0] or X1+dx>im.shape[1]: continue
                    if ban[Y0+dy:Y1+dy,X0+dx:X1+dx].any(): continue
                    s=im[Y0+dy:Y1+dy:2,X0+dx:X1+dx:2].astype(np.float32)
                    e=(((s-tgt[::2,::2])**2).sum(2)*w[::2,::2]).sum()/w[::2,::2].sum()
                    if calm:
                        rm=(tgt[::2,::2]*w[::2,::2,None]).sum((0,1))/w[::2,::2].sum(); e+=calm*((s-rm)**2).sum(2).mean()
                    e+=0.02*(abs(dx)+abs(dy))
                    if e<best[0]: best=(e,(dx,dy))
            if best[1] is None: print('none',x0,ya); continue
            dx,dy=best[1]; src=im[Y0+dy:Y1+dy,X0+dx:X1+dx].copy()
            # match tone smoothly from the known ring, then feather
            diff=(tgt-src)*w[...,None]
            k=(0,0); sg=14
            num=cv2.GaussianBlur(diff,k,sg); den=cv2.GaussianBlur(w,k,sg)[...,None]+1e-3
            src=np.clip(src+num/den*0.8,0,255)
            a=cv2.GaussianBlur(m.astype(np.float32),(0,0),1.3)[...,None]; a=np.maximum(a,m[...,None])
            im[Y0:Y1,X0:X1]=(tgt*(1-a)+src*a).astype(np.uint8); todo[Y0:Y1,X0:X1]=0; ban[Y0:Y1,X0:X1]=0
    return im
def mask(shape,boxes):
    m=np.zeros(shape[:2],np.uint8)
    for b in boxes: m[b[1]:b[3],b[0]:b[2]]=1
    return m
# arrival: only plain salt may be used, laid in as overlapping soft rounds
im=cv2.imread(D+'oum_arrival.jpg').astype(np.float32); src=im.copy()
hole=np.zeros(im.shape[:2],np.uint8)
def poly(p): cv2.fillPoly(hole,[np.array(p,np.int32)],1)
poly([(806,430),(806,352),(838,334),(872,334),(912,350),(932,384),(938,580),(938,645),(660,645),(655,440),(664,430),(690,428),(690,352),(740,352),(748,395),(786,470),(786,430)])
poly([(552,372),(610,372),(612,410),(680,404),(680,458),(612,462),(612,645),(546,645),(549,560),(530,492),(532,455),(548,420)])
ok=np.zeros(im.shape[:2],np.uint8)
ok[330:640,552:690]=1; ok[300:350,470:760]=1; ok[566:700,240:530]=1; ok[600:760,300:760]=1; ok[372:560,755:785]=0; ok[640:700,560:930]=1
ok[hole>0]=0
rng=np.random.default_rng(4)
R=26; yy,xx=np.mgrid[-R:R+1,-R:R+1]; soft=np.clip((R-np.hypot(xx,yy))/14,0,1)[...,None]
low=cv2.inpaint(im.astype(np.uint8),cv2.dilate(hole,np.ones((3,3)))*255,3,cv2.INPAINT_TELEA)
# the broad colour comes from the edges, the texture from real salt
keep=(1-hole).astype(np.float32); big=im*0; W=keep*0
for sg in (12,24,48,90):
    d=cv2.GaussianBlur(keep,(0,0),sg); n=cv2.GaussianBlur(im*keep[...,None],(0,0),sg)
    big+= n*(1/sg); W+=d*(1/sg)
tone=big/(W[...,None]+1e-4)
blur=cv2.GaussianBlur(im,(0,0),16)
er=cv2.erode(ok,np.ones((2*R+17,2*R+17),np.uint8)); cy,cx=np.nonzero(er)
work=np.where(hole[...,None]>0,tone,im); pts=[(y,x) for y in range(334,660,17) for x in range(530,952,17)]
rng.shuffle(pts)
for y,x in pts:
    Y=slice(y-R,y+R+1);X=slice(x-R,x+R+1)
    if not hole[Y,X].any(): continue
    # nearer rows have broader streaks: stay close to the row
    c=np.argsort(np.abs(cy-y)+rng.random(len(cy))*60)[:300]; k=rng.choice(c)
    v=slice(cy[k]-R,cy[k]+R+1);u=slice(cx[k]-R,cx[k]+R+1)
    t=src[v,u]-blur[v,u]+tone[Y,X]
    work[Y,X]=work[Y,X]*(1-soft)+t*soft
h=cv2.GaussianBlur(cv2.dilate(hole,np.ones((3,3))).astype(np.float32),(0,0),1.6)[...,None]
im=np.clip(src*(1-h)+work*h,0,255).astype(np.uint8)
cv2.imwrite('/tmp/work/oum_arrival.png',im)
im=cv2.imread(D+'lowtide_night.jpg')
f=lambda a,b,c,d:(int(a*.525)-3,int(300+(b*1.05-930)/2)-3,int(c*.525)+3,int(300+(d*1.05-930)/2)+3)
B=[f(125,1350,190,1500),f(422,1228,485,1375),f(782,1085,838,1200),f(957,1152,1012,1272),f(920,1420,1065,1600),f(1293,975,1375,1090),(558,230,575,264)]
g=lambda a,b,c,d:(720+a//3-1,130+b//3-1,720+c//3+2,130+d//3+2)
W=[g(752,550,822,697)]
H=[g(x-28,y-32,x+28,y+38) for x,y in [(510,420),(632,420),(447,452),(622,455),(428,490),(516,490),(603,490),(967,420),(1055,420),(1134,420),(982,490),(1077,490),(1167,490)]]
C=[g(685,150,745,275),g(782,150,858,254),g(900,150,960,275)]
A=mask(im.shape,B+W+H+C)
im=heal(im,B,A,range(-120,121,4),range(-160,161,4),tile=34,calm=.25,keep=[f(285,1145,335,1375),f(415,1430,480,1608),f(525,1000,570,1200),f(680,970,720,1130),f(1245,1150,1300,1375),f(1120,1400,1180,1600),f(935,970,975,1135),f(200,1270,270,1500),f(570,1180,945,1490),f(1035,1040,1240,1260)])
A=mask(im.shape,W+H+C)
im=heal(im,W,A,range(0,1),range(-120,121,1),ring=4,tile=60)
top=[g(x-28,y-32,x+28,428) for x,y in [(510,420),(632,420),(967,420),(1055,420),(1134,420)]]
A=mask(im.shape,H+C); im=heal(im,top,A,range(0,1),range(-60,61),ring=3)
def stamp(x0,x1,rows):
    y=130+525//3; b=im[y:y+23,720+x0//3-1:720+x1//3+2].copy()
    for l,r,t in rows:
        w=(r-l)//3+3; q=cv2.resize(b,(w,23),interpolation=cv2.INTER_AREA); Y=130+(t-2)//3; X=720+l//3-1
        im[Y:Y+23,X:X+w]=q
    im[y:y+23,720+x0//3-1:720+x1//3+2]=b
# only the front bench is unobstructed, so the three behind it are cut from it
stamp(355,670,[(428,704,425),(407,693,455),(383,682,490)])
stamp(910,1242,[(910,1192,425),(910,1207,455),(910,1222,490)])
# whatever a horizontal match could not reach, and the wall behind the table
im=heal(im,C[:1]+C[2:],mask(im.shape,C),range(-8,9),range(-70,71),ring=4)
x0,y0,x1,y1=C[1]
pur=np.median(im[y0-8:y0-1,x0:x1].reshape(-1,3),0); n=np.random.default_rng(1).normal(0,2.5,(y1-y0,x1-x0,1))
for y in range(y0,y1-1):
    im[y,x0:x1]=np.clip(pur*(1-.12*(y-y0)/(y1-y0))+n[y-y0]+3*np.sin(np.arange(x1-x0)*.8)[:,None],0,255)
q=im[130+386//3:130+424//3,720+1196//3:720+1222//3]
Y=slice(130+386//3,130+424//3)
for x in range(720+936//3,720+1168//3,q.shape[1]): im[Y,x:x+q.shape[1]]=q[:,::(-1 if (x//q.shape[1])%2 else 1)]
cv2.imwrite('/tmp/work/lowtide_night.png',im)
a=cv2.imread('/tmp/work/oum_arrival.png')
S=np.vstack([a[330:640,440:1000].repeat(1,0),]); cv2.imwrite('/tmp/work/p1.jpg',cv2.resize(S,None,fx=2.5,fy=2.5))
cv2.imwrite('/tmp/work/p3.jpg',cv2.resize(im[130:400,720:1240],None,fx=2.5,fy=2.5));cv2.imwrite('/tmp/work/p2.jpg',cv2.resize(im,None,fx=1.25,fy=1.25))
