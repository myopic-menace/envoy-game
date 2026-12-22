import sys; sys.path.insert(0,'/tmp/work/art3d')
from town import *
def bis(): return [mat('bi%d'%i,tuple(np.array(c)**1.35),.22,metal=.85,coat=.6,noise=(2.5,tuple(np.array(d)**1.35))) for i,(c,d) in enumerate((((.75,.20,.42),(.85,.45,.20)),((.85,.55,.12),(.55,.70,.20)),((.15,.60,.38),(.10,.45,.65)),((.12,.32,.72),(.40,.18,.65)),((.52,.16,.62),(.85,.25,.45))))]
def hopper(c,s,B,rz=0,k=0,n=4,asp=(1,1,1),rx=0):
    root=bpy.data.objects.new('hp',None); bpy.context.collection.objects.link(root); L=[]
    a=np.array(asp,float); L.append(box((0,0,0),tuple(a*s),B[k%5],bev=.02*s))
    for i in range(1,n):
        w=s*(1-i*.235); h=s*(1+i*.15)
        for ax in range(3): d=a*w; d[ax]=a[ax]*h; L.append(box((0,0,0),tuple(d),B[(k+i+ax)%5],bev=.015*s))
    for o in L: o.parent=root
    root.location=c; root.rotation_euler=(rx,0,rz); return root
def quartz(c,s,m,d=(0,0,1),n=6):
    o=lathe([(0,1.0),(.20,.78),(.24,.1),(.20,-.05),(0,-.08)],(0,0,0),m,n=n); [setattr(p,'use_smooth',False) for p in o.data.polygons]; o.scale=(s,s,s); o.location=c; import mathutils; o.rotation_euler=mathutils.Vector(d).to_track_quat('Z','Y').to_euler(); return o
def eyes(x,y,z,r,c,sep):
    m=mat('ey',c,.3,emit=3.2,emitcol=c)
    for s in(-1,1): lathe([(0,r*1.15),(r*.6,r*.95),(r,0),(r*.6,-r*.95),(0,-r*1.15)],(x+s*sep,y,z),m,n=20); lathe([(0,r*.3),(r*.3,0),(0,-r*.3)],(x+s*sep+r*.3,y-r*1.0,z+r*.4),mat('gl',(1,1,1),.3,emit=5),n=10)
def filings(c,r,n,seed,m,L=.10):
    R=np.random.default_rng(seed)
    for _ in range(n): d=nrm(R.normal(0,1,3)); p=np.array(c)+d*r*R.uniform(.7,1.1); tube([tuple(p),tuple(p+d*L*R.uniform(.5,1.2))],.010,m)
def happened(who,step=0):
    B=bis(); I=mat('iron',(.10,.10,.12),.45,metal=.8,noise=(3,(.20,.13,.10)),bump=(9,.6)); K=mat('blk',(.02,.02,.03),.25,metal=.6,coat=.5); k=.18 if step else 0; q=mat('qz',(.78,.72,.95),.12,coat=1,sss=.2,emit=.25,emitcol=(.7,.6,1))
    if who=='luckily':
        hopper((0,.05,.10),.62,B,.0,0,4,(1,.85,1.05)); box((0,-.44,.10),(.46,.10,.40),K,bev=.05); eyes(0,-.50,.14,.055,(1,.85,.45),.12); tube([(-.08,-.51,.0),(0,-.515,-.02),(.08,-.51,.0)],.013,mat('mo',(1,.85,.45),.3,emit=3,emitcol=(1,.85,.45)))
        for i,(x,z,s) in enumerate(((0,.72,.30),(-.27,.62,.20),(.27,.62,.20))): hopper((x,.05,z),s,B,.5+i,i+1,3)
        hopper((0,.05,-.72),.80,B,.12,2,4,(1.05,.8,.95)); hopper((0,.05,-1.38),.52,B,.6,4,3)
        r=np.random.default_rng(2) # a skirt of standing filings
        for i in range(230): a=r.uniform(0,2*np.pi); t=r.uniform(0,1); z=-1.55-1.30*t; R=.30+.50*t; p=np.array((R*np.cos(a),.05+R*np.sin(a),z)); d=nrm(np.array((np.cos(a),np.sin(a),-1.1))); lathe([(0,0),(0,0)],p,K,n=3) if 0 else tube([tuple(p),tuple(p+d*.13),tuple(p+d*.26)],.030*(1-.3*t),K if i%7 else B[i%5])
        lathe([(0,-1.5),(.28,-1.55),(.78,-2.80),(.74,-2.88),(0,-2.88)],(0,.05,0),K,n=40)
        for s in(-1,1): hopper((s*.80,-.05+s*k*.5,-.55),.30,B,.4,1,3); hopper((s*.98,-.32+s*k,-1.12),.26,B,.2,3,3); [quartz((s*.98+a*.10,-.42+s*k,-1.28),.17,B[(2+int(a))%5],(a*.4,-.4,-1)) for a in(-1,0,1)]; filings((s*.88,-.16,-.84),.10,10,3,K,.05)
    if who=='onlyjust':
        f=F((-.8,-.8,-1.0),(.8,.8,.9),70); f.add(f.ell((0,.05,-.05),(.50,.44,.48)),.05); r=np.random.default_rng(3); [f.add(f.ell((r.uniform(-.4,.4),.05+r.uniform(-.3,.3),r.uniform(-.4,.3)),(.22,.22,.22)),.10) for _ in range(9)]; f.mesh('h',I); eyes(0,-.42,.05,.105,(.55,.95,1),.185); tube([(.07*np.cos(a),-.475,-.17-.04*np.sin(a)) for a in np.linspace(0,np.pi,12)],.015,mat('mo',(.55,.95,1),.3,emit=3,emitcol=(.55,.95,1)))
        for a,s in((0,.42),(.45,.32),(-.5,.30),(.15,.30)): quartz((a*.45,.10,.38),s,q,(a,.15,1))
        hopper((.34,.12,.30),.16,B,.3,1,3); hopper((0,.05,-.98),.62,B,.3,3,4,(1,.85,.8)); 
        for s in(-1,1): f=F((-.3,-.3,-.3),(.3,.3,.3),40); f.add(f.ell((0,0,0),(.15,.15,.15)),.02); o=f.mesh('hd',I); o.location=(s*.62,-.18+s*k,-1.05); f=F((-.4,-.5,-.3),(.4,.4,.3),44); f.add(f.ell((0,-.04,0),(.20,.26,.15)),.02); o=f.mesh('ft',I); o.location=(s*.26,s*k*1.5,-1.70+(.08 if step and s>0 else 0)); filings((s*.26,0,-1.45),.10,10,4,K,.05)
    if who=='wellk':
        R_=mat('rust',(.36,.15,.07),.7,metal=.3,noise=(2.4,(.14,.09,.08)),bump=(8,.9)); f=F((-1.3,-1.1,-1.6),(1.3,1.1,1.0),80); r=np.random.default_rng(5); f.add(f.ell((0,.1,-.75),(.92,.72,.80)),.05); f.add(f.ell((0,-.02,.12),(.50,.44,.42)),.18); [f.add(f.ell((r.uniform(-.7,.7),.1+r.uniform(-.5,.4),r.uniform(-1.3,-.2)),(.30,.28,.26)),.12) for _ in range(12)]; f.mesh('b',R_); eyes(0,-.42,.16,.06,(1,.72,.36),.16)
        for s in(-1,1): tube([(s*.08,-.44,.30),(s*.17,-.46,.335),(s*.26,-.41,.28)],.032,K)
        for i in range(120): x=r.uniform(-.30,.30); z=-.10-.45*r.random()*(1-abs(x)/.5); tube([(x,-.40-.06*r.random(),z+.06),(x*1.1,-.52,z-.10),(x*1.15,-.56,z-.26)],.016,K)
        for a,s in((-.5,.32),(-.1,.45),(.35,.30)): quartz((a*.7-.35,.25,.02),s,q,(a-.3,.2,1))
        for s in(-1,1): f=F((-.4,-.4,-.4),(.4,.4,.4),40); f.add(f.ell((0,0,0),(.22,.22,.20)),.03); o=f.mesh('hd',R_); o.location=(s*1.02,-.42+s*k,-1.10); f=F((-.5,-.6,-.4),(.5,.5,.4),44); f.add(f.ell((0,-.05,0),(.32,.40,.20)),.03); o=f.mesh('ft',R_); o.location=(s*.45,s*k*1.4,-1.92+(.08 if step and s>0 else 0))
        tube([(1.05,-.50+k,-2.0),(1.05,-.50+k,.30)],.045,I); ring((1.05,-.50+k,.46),.17,.03,I); h=bpy.context.collection.objects[-1]; h.rotation_euler=(0,0,0); quartz((1.05,-.50+k,.30),.38,mat('lamp',(1,.80,.45),.2,emit=2.4,emitcol=(1,.66,.28)))
    if who=='newone':
        f=F((-.8,-.8,-.9),(.8,.8,.9),70); r=np.random.default_rng(11); f.add(f.ell((0,.05,.02),(.44,.40,.42)),.05); [f.add(f.ell((r.uniform(-.35,.35),.05+r.uniform(-.2,.3),r.uniform(-.2,.35)),(.18,.18,.18)),.10) for _ in range(7)]; f.mesh('h',mat('new',(.24,.22,.26),.35,metal=.8,noise=(3,(.12,.12,.16)),bump=(9,.5))); eyes(0,-.38,.06,.115,(1,.86,.50),.175); lathe([(0,.03),(.035,0),(0,-.03)],(0,-.43,-.13),mat('mo',(1,.86,.5),.3,emit=3,emitcol=(1,.86,.5)),n=14)
        [quartz((a*.4,.08,.34),s,q,(a,.2,1)) for a,s in((.3,.30),(-.25,.36),(.0,.24))]; hopper((0,.05,-.72),.50,B,.2,1,4); Cu=mat('cu',(.90,.34,.13),.22,metal=.9,coat=.5,emit=.35,emitcol=(1,.35,.10)); [ring((0,0,0),.10+.035*i,.022,Cu) for i in range(4)]
        for i,o in enumerate(list(bpy.context.collection.objects)[-4:]): o.rotation_euler=(math.radians(90),0,0); o.location=(0,-.36-.012*i,-.70)
        for s in(-1,1): hopper((s*.48,-.22+s*k,-.86),.17,B,.4,2,3); hopper((s*.22,-.10+s*k,-1.22+(.06 if step and s>0 else 0)),.24,B,.1,4,3,(1,1.3,.7))
CL=('luckily','onlyjust','wellk','newone')
_b2=crew.build
crew.build=lambda who,step=0: happened(who,step) if who in CL else _b2(who,step)
# rooms
def ground(m,x0,x1,yb,yf,bot=True):
    N=(170,96); xs=np.linspace(x0,x1,N[0]); ys=np.linspace(yf,yb,N[1]); r=np.random.default_rng(6); n=gaussian_filter(r.normal(0,1,(N[1],N[0])),5); n/=n.std(); n2=gaussian_filter(r.normal(0,1,(N[1],N[0])),1.6); n2/=n2.std(); Z=-.05+.035*n+.016*n2
    v=[(xs[i],ys[j],Z[j,i]) for j in range(N[1]) for i in range(N[0])]; f=[[j*N[0]+i,j*N[0]+i+1,(j+1)*N[0]+i+1,(j+1)*N[0]+i] for j in range(N[1]-1) for i in range(N[0]-1)]; mesh('gr',v,f,m); box((0,(yb+yf)/2,-.45),(x1-x0,yb-yf,.6),m,bev=.02)
    if bot: box((0,(yf+Y(16.4))/2,-.35),(2.3,yf-Y(16.4)+.1,.6),m,bev=.02)
def veins(n,seed,x0,x1,yb,yf,col,e):
    r=np.random.default_rng(seed); m=mat('vn',col,.2,emit=e,emitcol=col)
    for _ in range(n):
        p=np.array((r.uniform(x0,x1),r.uniform(yf,yb))); a=r.uniform(0,2*np.pi); P=[]
        for _ in range(r.integers(6,16)): P.append((float(np.clip(p[0],x0,x1)),float(np.clip(p[1],yf,yb)),.02)); a+=r.normal(0,.35); q_=a+r.normal(0,.75); p=p+r.uniform(.12,.30)*np.array((np.cos(q_),np.sin(q_)))
        tube(P,.009,m)
        if len(P)>7: k=len(P)//2; b=a+r.choice((-1,1))*.9; Q=[P[k]]; [Q.append((Q[-1][0]+.18*np.cos(b+r.normal(0,.7)),Q[-1][1]+.18*np.sin(b+r.normal(0,.7)),.02)) for _ in range(4)]; tube(Q,.006,m)
def cluster(x,ty,s,B,seed,q=None):
    r=np.random.default_rng(seed); y=Y(ty)
    for i in range(6): hopper((x+r.normal(0,.45)*s,y+r.normal(0,.30)*s,(.25+.45*r.random()*(i<3))*s),r.uniform(.45,.85)*s,B,r.uniform(0,1.5),int(r.integers(0,5)),4,rx=r.normal(0,.12))
    if q: [quartz((x+r.normal(0,.55)*s,y-.2*s+r.normal(0,.3)*s,0),r.uniform(.7,1.5)*s,q,(r.normal(0,.35),r.normal(0,.2),1)) for _ in range(5)]
def arch(x,yb,B,I):
    for i,a in enumerate(np.linspace(-.15,np.pi+.15,13)): hopper((x+1.45*np.cos(a),yb-.1,.35+2.55*max(0,np.sin(a))),.72,B,a,i,4,rx=a)
    box((x,yb+.35,1.35),(2.3,.2,2.7),mat('hole',(.012,.010,.022),.9),bev=0)
def dressed(S,out,exp,bgc,cols=((.62,.70,1),(1,.72,.50))):
    s=bpy.context.scene; s.render.resolution_x=1152; s.render.resolution_y=768; d=30; cam((0,-d*CS,d*SN),(0,0,0),50,ortho=24); s.render.film_transparent=True; s.view_settings.exposure=exp; world((.26,.26,.42),.6)
    area((-8,-8,14),(0,0,0),6,2300,cols[0]); area((9,-13,9),(0,Y(7),2),7,1100,cols[1]); render(out); im=Image.open(out).convert('RGBA'); a=np.asarray(im).astype(np.float32); al=a[...,3:]/255; q=a[...,:3]*al+bgc*(1-al); Image.fromarray(np.clip(q,0,255).astype(np.uint8)).save(out)
def bolt(bg,x0,y0,x1,y1,seed,w=2.2,br=5,col=(215,225,255)):
    from PIL import ImageDraw
    H,W=bg.shape[:2]; r=np.random.default_rng(seed); L=Image.new('L',(W,H)); d=ImageDraw.Draw(L)
    def go(a,b,wd,k):
        n=22; t=np.linspace(0,1,n); off=np.cumsum(r.normal(0,1,n)); off-=np.linspace(0,off[-1],n); ln=math.hypot(b[0]-a[0],b[1]-a[1]); nx,ny=-(b[1]-a[1])/ln,(b[0]-a[0])/ln; P=[(a[0]+(b[0]-a[0])*q+nx*o*ln*.014,a[1]+(b[1]-a[1])*q+ny*o*ln*.014) for q,o in zip(t,off)]; d.line(P,fill=int(255*min(1,.45+.55*k)),width=max(1,int(wd)),joint='curve')
        if k>.4:
            for _ in range(br): i=r.integers(3,n-3); go(P[i],(P[i][0]+r.normal(0,.20)*ln,P[i][1]+r.uniform(.08,.30)*(b[1]-a[1])),wd*.45,k*.45)
    go((x0,y0),(x1,y1),w*1.6,1); q=np.asarray(L).astype(np.float32)/255; c=np.array(col,np.float32)
    return bg+(q[...,None]*1.1+gaussian_filter(q,5)[...,None]*1.6+gaussian_filter(q,26)[...,None]*2.6)*c
def stormsky(W,H,seed,hz=1.0,flash=()):
    r=np.random.default_rng(seed); yy,xx=np.mgrid[0:H,0:W].astype(np.float32); n=sum(gaussian_filter(r.normal(0,1,(H,W)),(s*.45,s))/gaussian_filter(r.normal(0,1,(H,W)),(s*.45,s)).std()*w for s,w in((90,1),(38,.55),(15,.28),(6,.12))); n=(n-n.min())/(n.max()-n.min()); a=np.array((20,16,44.)); b=np.array((92,72,142.)); c=np.array((196,120,126.)); t=np.clip(yy/(H*hz),0,1)[...,None]; q=n[...,None]**1.5; im=a*(1-q)+b*q; im=im*(1-.45*t**2)+c*(t**3)*q*.9
    for x,y,s in flash: g=np.exp(-(((xx-x)/s)**2+((yy-y)/(s*.6))**2)); im+=g[...,None]*n[...,None]*np.array((190,190,255.))*.95
    return im
def room_plain(S,out):
    reset(S,(1152,768)); B=bis(); x0,x1=X(.8),X(23.2); yb=Y(5.6); yf=Y(14.6); I=mat('iron',(.10,.10,.12),.5,metal=.7,bump=(9,.6)); q=mat('qz',(.70,.62,.95),.12,coat=1,emit=.3,emitcol=(.65,.5,1)); g=mat('gd',(.075,.070,.095),.42,coat=.35,noise=(1.4,(.16,.10,.10)),bump=(14,.8)); ground(g,x0,x1,yb,yf); veins(15,3,x0+.3,x1-.3,yb-.3,yf+.3,(.35,.70,1),.55)
    r=np.random.default_rng(12)
    for x in np.arange(x0+.3,x1,.85): 
        if min(abs(x-X(5)),abs(x-X(19)))<1.7: continue
        s=r.uniform(.6,1.25); hopper((x,yb+.25+r.uniform(-.1,.2),.45*s+r.uniform(0,.8)),s*1.05,B,r.uniform(0,1.5),int(r.integers(0,5)),4,(1,1,r.uniform(1,1.7)),rx=r.normal(0,.1))
    arch(X(5),yb,B,I); arch(X(19),yb,B,I); cluster(X(2.0),8.4,1.0,B,1,q); cluster(X(22.0),8.2,1.0,B,2,q); cluster(X(2.3),13.4,.85,B,3,q); cluster(X(21.8),13.4,.9,B,4,q)
    for x,ty,h in((9.2,7.6,3.6),(14.9,7.3,4.2),(7.0,10.6,2.4)): lathe([(0,1),(.03,.93),(.07,.5),(.12,.05),(.24,0),(0,0)],(X(x),Y(ty),0),I,n=12).scale=(1.6,1.6,h); bpy.context.collection.objects[-1].location=(X(x),Y(ty),0); bpy.context.collection.objects[-1].data.transform(__import__('mathutils').Matrix.Translation((-X(x),-Y(ty),0))); quartz((X(x),Y(ty),h-.15),.4,mat('gt',(.8,.95,1),.1,emit=1.2,emitcol=(.6,.85,1)))
    for i,x in enumerate((14.6,15.7,16.9)): f=F((-.6,-.6,-.4),(.6,.6,.6),36); f.add(f.ell((0,0,.12),(.38+.05*i,.32,.28)),.05); f.add(f.ell((.15,.05,.2),(.22,.22,.22)),.1); f.mesh('rk',I).location=(X(x),Y(13.4),0)
    m=bpy.data.materials; eyes(X(16.9),Y(13.4)-.40,.22,.05,(1,.85,.45),.10)
    bg=stormsky(1152,768,4,.5,((300,90,170),(860,60,140))); bg=bolt(bg,300,0,330,150,5,1.6); bg=bolt(bg,870,0,820,140,8,1.3); dressed(S,out,.75,bg)
def room_hollow(S,out):
    reset(S,(1152,768)); B=bis(); x0,x1=X(.8),X(23.2); yb=Y(5.6); yf=Y(14.6); g=mat('gd',(.085,.055,.14),.30,coat=.6,noise=(1.6,(.055,.075,.15)),bump=(5,.5)); ground(g,x0,x1,yb,yf); r=np.random.default_rng(4); Q=[mat('q%d'%i,c,.14,coat=1,emit=.10,emitcol=c,noise=(2,tuple(np.array(c)*.4))) for i,c in enumerate(((.36,.12,.72),(.16,.20,.78),(.60,.14,.55),(.08,.42,.62)))]
    H=(5.6-.75)/CS; box((0,yb+.10,H/2),(x1-x0,.3,H),mat('bk',(.07,.045,.14),.6),bev=0)
    for _ in range(330): x=r.uniform(x0-.1,x1+.1); z=r.uniform(0,H); quartz((x,yb-.02,z),r.uniform(.7,1.7)*(1.1-.35*z/H),Q[r.integers(0,4)],(r.normal(0,.40),-r.uniform(.5,1.0),r.normal(.35,.35)))
    for s in(-1,1):
        for _ in range(26): quartz((s*(x1+.10),r.uniform(yf,yb),-.1),r.uniform(.6,1.4),Q[r.integers(0,4)],(-s*r.uniform(.1,.7),r.normal(0,.3),1))
        for _ in range(22): quartz((s*r.uniform(1.6,x1),yf-.1,-.25),r.uniform(.5,.85),Q[r.integers(0,4)],(r.normal(0,.35),r.uniform(-.1,.3),1))
    for i,(x,ty,w,d) in enumerate(((4.4,8.6,1.5,.95),(8.0,8.0,1.2,.85),(19.4,8.7,1.7,1.0),(20.0,12.4,.85,.6))): lathe([(1.18,.0),(1.10,.16),(.92,.15),(.72,.03),(0,-.01)],(0,0,0),mat('bd%d'%i,(.10,.09,.13),.4,metal=.6),n=50); o=bpy.context.collection.objects[-1]; o.scale=(w,d,1); o.location=(X(x),Y(ty),0)
    bl=lathe([(0,.10),(.75,.09),(.80,.04)],(0,0,0),mat('blk',(.26,.27,.32),.6,metal=.7,bump=(60,1)),n=40); bl.scale=(.85,.6,1); bl.location=(X(20.0),Y(12.4)-.12,.04); dk=mat('dk',(.75,.62,.25),.5,metal=.6); [(lathe([(0,.03),(.10,.02),(.11,0)],(X(20.0)+a,Y(12.4)-.12+b,.15),dk,n=14),lathe([(0,.03),(.055,.02),(.06,0)],(X(20.0)+a+.09,Y(12.4)-.12+b+.07,.16),dk,n=12)) for a,b in((-.35,.1),(.05,.16),(.35,-.02),(-.12,-.18))]
    cluster(X(12),7.0,.75,B,9); [hopper((X(x),Y(ty),.2),.40,B,r.uniform(0,1),i,4) for i,(x,ty) in enumerate(((6.4,12.8),(7.2,13.2),(16.8,12.9)))]
    for x in(5,12,19): point((X(x),yb-1.6,2.8),240,(.72,.60,1),.5)
    point((X(20),Y(12.6),1.6),60,(1,.72,.45),.4); dressed(S,out,.70,np.array((10,8,22.)),((.80,.74,1),(1,.70,.62)))
def almost(c,s,B,I,q,cu=False):
    f=F((-1.3,-1.1,-.4),(1.3,1.1,1.1),60); r=np.random.default_rng(8); f.add(f.ell((0,0,.18),(.80,.60,.34)),.08); f.add(f.ell((-.48,-.05,.42),(.34,.30,.30)),.12); f.add(f.ell((.45,.10,.35),(.30,.34,.26)),.12); f.sub if 0 else None; o=f.mesh('al',I); o.scale=(s,)*3; o.location=c
    for a,b,z,k in((-.75,.2,.5,1),(.10,.35,.62,3),(.62,-.15,.42,2),(-.25,-.42,.30,4)): hopper((c[0]+a*s,c[1]+b*s,c[2]+z*s),.30*s,B,a,k,4)
    [quartz((c[0]+a*s,c[1]+.1*s,c[2]+.45*s),.42*s,q,(a,.1,1)) for a in(-.5,-.2,.35)]; o=lathe([(0,.0),(.12,.02),(.17,.07),(.13,.0)],(0,0,0),mat('ho',(.01,.01,.015),.6),n=24); o.rotation_euler=(math.radians(75),0,0); o.location=(c[0]+.08*s,c[1]-.60*s,c[2]+.30*s); o.scale=(s,)*3
def heap(x,y,s,r,Ru,i):
    f=lathe([(0,.26),(.12,.22),(.26,.08),(.33,0)],(0,0,0),Ru,n=11); f.location=(x,y,0); f.scale=(s*r.uniform(.8,1.1),s*r.uniform(.8,1.1),s*r.uniform(.7,1.2)); c=((.75,.72,.68),(.45,.25,.22),(.25,.40,.42),(.70,.55,.28),(.42,.38,.55))[i%5]; o=lathe([(0,.055),(.06,.03),(.075,0),(.05,-.03),(0,-.045)],(x,y,.25*f.scale[2]+.03),mat('pb%d'%(i%5),c,.4,coat=.4),n=12)
def room_field(S,out):
    reset(S,(1152,768)); B=bis(); x0,x1=X(.8),X(23.2); yb=Y(5.6); yf=Y(14.6); I=mat('iron',(.11,.11,.13),.45,metal=.7,noise=(3,(.20,.12,.09)),bump=(9,.6)); q=mat('qz',(.70,.62,.95),.12,coat=1,emit=.3,emitcol=(.65,.5,1)); g=mat('gd',(.070,.066,.090),.42,coat=.4,noise=(1.2,(.13,.085,.09)),bump=(14,.8)); ground(g,x0,x1,yb,yf); veins(11,9,x0+.3,x1-.3,yb-.3,yf+.3,(.35,.70,1),.5); r=np.random.default_rng(3); Ru=mat('ru',(.32,.13,.06),.85,noise=(5,(.18,.07,.04)),bump=(20,.8)); i=0
    for ty in np.arange(6.4,14.2,.72):
        for x in list(np.arange(1.5,6.6,.72))+list(np.arange(17.5,22.8,.72)): heap(X(x)+r.normal(0,.05),Y(ty)+r.normal(0,.05),r.uniform(.75,1.0),r,Ru,i); i+=1
    for x in np.arange(x0+.2,x1,1.15): s=r.uniform(.3,.6); hopper((x,yb+.15,.2*s),s,B,r.uniform(0,1.5),int(r.integers(0,5)),4)
    almost((0,Y(9.4),0),1.05,B,I,q); ring((0,Y(9.4),.02),1.9,.03,mat('rg',(.45,.80,1),.2,emit=1.2,emitcol=(.45,.80,1))); lathe([(0,.30),(.42,.30),(.50,.20),(.46,0),(0,0)],(X(15.2),Y(10.4),0),I,n=9); point((0,Y(9.8),1.7),120,(.65,.75,1),.4)
    bg=stormsky(1152,768,9,.5,((560,80,260),(200,90,120),(980,70,120))); bg=bolt(bg,600,0,575,165,3,2.4); bg=bolt(bg,190,0,240,150,12,1.2); dressed(S,out,.75,bg)
# scenes
def scene_storm(S,out):
    W,H=1280,800; reset(S,(W,H),True); world((.10,.10,.2),.5); r=np.random.default_rng(5); g=mat('pl',(.05,.045,.06),.6,noise=(.9,(.17,.09,.08)),bump=(4,.8)); lathe([(3.0*np.sin(a),3.0*np.cos(a)) for a in np.linspace(.001,np.pi-.001,90)],(0,0,0),g,n=140); area((-9,-7,6),(0,0,0),4,4200,(1,.80,.62)); area((8,3,2),(0,0,0),4,2200,(.5,.5,1)); cam((0,-14,0),(-.9,0,-.25),52); render('/tmp/work/_s.png'); bg=stars_bg(W,H,71,[(10,10,34),(30,24,74),(86,50,120),(220,128,110)]); comp('/tmp/work/_s.png',bg,out,.3)
    a=np.asarray(Image.open(out).convert('RGB')).astype(np.float32); M=np.asarray(Image.open('/tmp/work/_s.png').convert('RGBA'))[...,3].astype(np.float32)/255; yy,xx=np.mgrid[0:H,0:W].astype(np.float32); ys,xs=np.where(M>.5); cx,cy=xs.mean(),ys.mean(); R=(xs.max()-xs.min())/2; u,v=(xx-cx)/R,(yy-cy)/R; rr=np.clip(u*u+v*v,0,1); z=np.sqrt(1-rr); lon=np.arctan2(u,z); lat=np.arcsin(np.clip(v,-1,1)) # clouds wrapped like a scarf
    nx=gaussian_filter(r.normal(0,1,(400,800)),(5,22),mode='wrap')+.55*gaussian_filter(r.normal(0,1,(400,800)),(2.5,8),mode='wrap')*1.0; nx=nx/nx.std(); [None for _ in ()]; f_=gaussian_filter(r.normal(0,1,(400,800)),(1.0,3.5),mode='wrap'); f2=gaussian_filter(r.normal(0,1,(400,800)),(.6,1.4),mode='wrap'); nx=nx+.40*f_/f_.std()+.20*f2/f2.std(); nx=(nx-nx.mean())/nx.std(); from scipy.ndimage import map_coordinates; A=lat*1.0+.38*lon; nn=map_coordinates(nx,[((A+np.pi)/(2*np.pi)*400)%400,((lon-.6*lat+np.pi)/(2*np.pi)*800)%800],order=1,mode='wrap'); band=np.exp(-((A)/.55)**2)*1.5+.25; cl=np.clip((nn*.5+.35)*band,0,1)*M; lit=np.clip(-.62*u-.35*v+.62*z,0.03,1)[...,None]; C=(np.array((168,150,196.))*lit*1.25+np.array((26,20,52.))); a=a*(1-cl[...,None]*.88)+C*cl[...,None]*.88
    for x,y,s,k in((.15,.12,.10,1),(-.35,-.05,.07,.8),(.48,-.30,.08,.9),(-.05,.45,.06,.7),(.30,.42,.07,.7),(-.55,.30,.05,.6)): gl=np.exp(-(((u-x)/s)**2+((v-y)/(s*.7))**2))*M*(.35+cl); a+=gl[...,None]*np.array((120,125,190.))*k*.8
    b=a.copy(); b=bolt(b,cx+.12*R,cy+.06*R,cx+.24*R,cy+.22*R,3,1.0,3); b=bolt(b,cx+.45*R,cy-.36*R,cx+.54*R,cy-.22*R,7,.8,3); b=bolt(b,cx-.38*R,cy-.10*R,cx-.30*R,cy+.04*R,8,.8,3); Image.fromarray(np.clip(b,0,255).astype(np.uint8)).save(out)
def place(who,p,sc,rz,foot):
    pre=set(bpy.context.collection.objects); happened(who,0); root=bpy.data.objects.new(who,None); bpy.context.collection.objects.link(root)
    for o in list(bpy.context.collection.objects):
        if o not in pre and o is not root and o.parent is None: o.parent=root
    root.scale=(sc,)*3; root.location=(p[0],p[1],foot*sc+p[2]); root.rotation_euler=(0,0,rz); return root
def plainfloor(): 
    g=mat('gd',(.060,.056,.080),.38,coat=.45,noise=(.8,(.12,.08,.09)),bump=(8,.8)); r=np.random.default_rng(6); N=120; xs=np.linspace(-16,16,N); ys=np.linspace(-6,26,N); n=gaussian_filter(r.normal(0,1,(N,N)),2.5); n/=n.std(); v=[(xs[i],ys[j],-.05+.06*n[j,i]) for j in range(N) for i in range(N)]; mesh('fl',v,[[j*N+i,j*N+i+1,(j+1)*N+i+1,(j+1)*N+i] for j in range(N-1) for i in range(N-1)],g)
def back(png,out,seed,bolts,flash,hz):
    W,H=1280,800; bg=stormsky(W,H,seed,hz,flash)
    for b in bolts: bg=bolt(bg,*b)
    comp(png,np.clip(bg,0,255),out,.5)
def scene_field(S,out):
    W,H=1280,800; reset(S,(W,H),True); world((.20,.18,.36),.6); B=bis(); I=mat('iron',(.11,.11,.13),.45,metal=.7,noise=(3,(.20,.12,.09)),bump=(9,.6)); q=mat('qz',(.70,.62,.95),.12,coat=1,emit=.4,emitcol=(.65,.5,1)); plainfloor(); Ru=mat('ru',(.32,.13,.06),.85,noise=(5,(.18,.07,.04)),bump=(20,.8)); r=np.random.default_rng(3); i=0
    for yy in np.arange(2.5,15,1.2):
        for x in np.arange(-11,11.1,1.05): heap(x+r.normal(0,.1),yy+r.normal(0,.1),r.uniform(1.0,1.4),r,Ru,i); i+=1
    almost((1.5,-.3,0),1.15,B,I,q); place('wellk',(-1.7,.2,0),.80,.55,2.1); area((-6,-8,6),(0,0,.5),3,1100,(1,.74,.55)); area((3,6,9),(0,0,0),5,1900,(.62,.68,1)); point((-.95,-1.0,1.9),110,(1,.66,.32),.2); cam((0,-11,2.2),(0,0,1.45),46); render('/tmp/work/_f.png'); back('/tmp/work/_f.png',out,15,[(880,0,800,330,4,2.4),(260,0,300,330,9,1.3)],((840,120,280),(280,120,150)),.6)
def scene_oh(S,out):
    W,H=1280,800; reset(S,(W,H),True); world((.24,.22,.42),.7); plainfloor(); B=bis(); place('newone',(.1,-.2,0),1.30,.10,1.36); place('wellk',(-3.1,2.4,0),.78,.75,2.1); place('onlyjust',(3.0,1.9,0),.72,-.5,1.88); place('luckily',(4.7,4.6,0),.85,-.4,2.88); Cu=mat('cc',(1,.45,.18),.3,emit=1); r=np.random.default_rng(4)
    for _ in range(46): a=r.uniform(0,2*np.pi); d=r.uniform(1.0,2.4); p=(d*np.cos(a)+.1,d*np.sin(a)-.2,r.uniform(.02,1.8)); lathe([(0,.03),(.02,0),(0,-.03)],p,mat('sp',(1,.80,.45),.3,emit=6,emitcol=(1,.70,.32)),n=8,scale=r.uniform(.5,1.3))
    area((-5,-8,5),(0,0,1),3,1000,(1,.80,.62)); area((0,5,9),(0,0,0),4,2100,(.70,.74,1)); point((0,-1.7,1.0),85,(1,.75,.45),.4); cam((0,-10.2,1.9),(.1,0,1.45),46); render('/tmp/work/_o.png'); back('/tmp/work/_o.png',out,22,[(640,0,600,300,6,2.8,6)],((620,150,330),),.6)
if __name__=='__main__':
    a=sys.argv
    if a[1]=='p':
        C={'luckily':((1.7,-6.6,.35),(0,0,-.05),88),'wellk':((1.8,-7.2,.35),(.05,0,-.30),84),'onlyjust':((1.5,-6.4,.35),(0,0,-.10),92),'newone':((1.5,-6.0,.35),(0,0,-.18),98)}[a[2]]; _c=crew.cam; crew.cam=lambda *q: _c(*C); crew.portrait(a[2],a[3],int(a[4]),int(a[5]))
    elif a[1]=='s':
        import inspect; s_=inspect.getsource(crew.sheet).replace(".get(who,.74); bot=-2.95",".get(who,{'luckily':.95,'onlyjust':.80,'wellk':.78,'newone':.75}[who]); bot={'luckily':-2.95,'onlyjust':-1.90,'wellk':-2.20,'newone':-1.42}[who]"); exec(s_,crew.__dict__); crew.sheet(a[2],a[3],int(a[4]))
    else: globals()[a[1]](int(a[2]),a[3])
