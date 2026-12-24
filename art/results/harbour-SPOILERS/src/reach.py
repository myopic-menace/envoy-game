import sys; sys.path.insert(0,'/tmp/work/art3d')
from crew import *
import rooms
def mats():
    d={}; d['wood']=mat('w',(.03,.17,.19),.42,noise=(1.6,(.02,.10,.13)),coat=.3); d['wood2']=mat('w2',(.05,.24,.26),.35,noise=(2,(.03,.15,.18)),coat=.4)
    d['dark']=mat('dark',(.02,.03,.05),.6); d['brass']=mat('brass',(.72,.47,.18),.28,metal=1,bump=(30,.12)); d['wall']=mat('wall',(.10,.26,.30),.55,noise=(1.2,(.05,.15,.20)),bump=(10,.2),coat=.15)
    d['cream']=mat('cream',(.78,.66,.46),.6); d['iron']=mat('iron',(.18,.20,.24),.45,metal=.8); d['red']=mat('red',(.50,.09,.05),.4,coat=.4); return d
def floor(m,a,b):
    x0,x1=X(.8),X(23.2); yb=Y(5.6); yf=Y(14.6); T=[mat('t%d'%i,tuple(np.array(a if i<4 else b)*k),.35,noise=(2.5,tuple(np.array(a if i<4 else b)*k*.75)),coat=.3) for i,k in enumerate((.85,.95,1.05,1.15)*2)]
    box((0,(yb+yf)/2,-.16),(x1-x0,yb-yf,.2),m['dark'],bev=0); w=1.12; R=np.random.default_rng(8)
    for i in range(int((x1-x0)/w)+1):
        for j in range(int((yb-yf)/w)+1):
            cx=x0+w*(i+.5); cy=yb-w*(j+.5)
            if cx+w/2>x1+.02 or cy-w/2<yf-.02: 
                ww=min(x1-(cx-w/2),w); hh=min((cy+w/2)-yf,w)
                if ww<.1 or hh<.1: continue
                box((cx-w/2+ww/2,cy+w/2-hh/2,-.08),(ww-.05,hh-.05,.16),T[R.integers(0,4)],bev=.03); continue
            box((cx,cy,-.08),(w-.05,w-.05,.16),T[R.integers(0,4)],bev=.03)
            lathe([(0,.012),(.13,.012),(.14,0)],(cx+w/2,cy-w/2,0),T[4+R.integers(0,4)],n=16)
def shell2(m,top=True,bot=True,ports=()):
    x0,x1=X(.8),X(23.2); yb=Y(5.6); yf=Y(14.6); H=(5.6-.75)/CS
    box((0,yb+.2,H/2),(x1-x0,.35,H),m['wall'],bev=0)
    for x in np.linspace(x0+.2,x1-.2,11):
        if top and abs(x)<1.8: continue
        if any(abs(x-X(q))<w for q,w in ports): continue
        k=np.linspace(0,1,24); P=[(x,yb-.05-.22*math.sin(q*math.pi*.5)-.7*q**5,H*q) for q in k]; tube(P,.15,m['wood2']); tube([(p[0],p[1]-.17,p[2]) for p in P],.035,m['brass'])
        for z in(.7,2.2,3.7): lathe([(0,.05),(.06,.02),(.07,0)],(x,yb-.42,z),m['brass'],n=10)
    box((0,yb-.05,.16),(x1-x0,.24,.34),m['wood2']); box((0,yb-.32,H-.02),(x1-x0+.3,.9,.26),m['wood2']); box((0,yb-.80,H-.02),(x1-x0+.3,.07,.12),m['brass'],bev=.01)
    for s in(-1,1): box((s*(x1+.12),(yb+yf)/2,.14),(.28,yb-yf+.6,.55),m['wood2']); box((s*x1,(yb+yf)/2,.42),(.06,yb-yf+.4,.06),m['brass'],bev=.01)
    if bot:
        box((0,(yf+Y(16.3))/2,-.12),(2.2,yf-Y(16.3),.2),m['wood2'],bev=.02)
        for s in(-1,1): L=x1-1.1; box((s*(1.1+L/2),yf-.12,.14),(L+.2,.28,.55),m['wood2']); box((s*(1.1+L/2),yf,.42),(L,.06,.06),m['brass'],bev=.01); box((s*1.2,(yf+Y(16.4))/2,.05),(.16,yf-Y(16.4),.38),m['wood2'])
    else: box((0,yf-.12,.14),(x1*2+.2,.28,.55),m['wood2']); box((0,yf,.42),(x1*2,.06,.06),m['brass'],bev=.01)
    if top: # round pressure door
        a=np.linspace(0,2*np.pi,60); c=lambda r:[(r*np.cos(q),yb-.25,1.95+r*np.sin(q)*1.18) for q in a]
        o=mesh('dr',[(1.45*np.cos(q),yb-.14,1.95+1.45*1.18*np.sin(q)) for q in a[:-1]],[list(range(59))],m['wood'],smooth=False); tube(c(1.5),.20,m['wood2']); tube([(p[0],p[1]-.18,p[2]) for p in c(1.5)],.05,m['brass']); tube(c(.95),.05,m['brass']); tube(c(.5),.10,m['brass'])
        for q in np.linspace(0,2*np.pi,7)[:-1]: tube([(.12*np.cos(q),yb-.28,1.95+.14*np.sin(q)),(.95*np.cos(q),yb-.28,1.95+1.12*np.sin(q))],.045,m['brass'])
        for q in np.linspace(0,2*np.pi,13)[:-1]: lathe([(0,.09),(.08,.05),(.10,0)],(1.5*np.cos(q),yb-.46,1.95+1.77*np.sin(q)),m['brass'],n=10)
    return yb,yf,H
def port(x,z,r,yb,m,bg): rooms.porthole(x,z,r,yb,{'wood2':m['wood2'],'brass':m['brass']},bg)
def coral(x,ty,s,col,seed,e=.22):
    r=np.random.default_rng(seed); c=mat('cor',col,.5,emit=e,emitcol=col); y=Y(ty)
    def br(p,d,L,w,k):
        q=[np.array(p)+np.array(d)*L*t+np.array((0,0,.1*L))*t*t for t in np.linspace(0,1,6)]; tube([tuple(v) for v in q],w,c); lathe([(0,w*1.5),(w*1.3,0),(0,-w*1.5)],tuple(q[-1]),c,n=10)
        if k:
            for _ in range(r.integers(2,4)): n=nrm(np.array(d)+r.normal(0,.55,3)+np.array((0,0,.25))); br(tuple(q[-1]),n,L*r.uniform(.6,.8),w*.72,k-1)
    for _ in range(4): br((x+r.normal(0,.12)*s,y,0),nrm(np.array((r.normal(0,.4),r.normal(0,.25),1.))),.55*s,.085*s,3)
def console(x,ty,w,m,flip=0):
    y=Y(ty,.8); box((x,y,.45),(w,.8,.9),m['wood2'],bev=.12); o=box((x,y-.05,1.0),(w-.15,.75,.12),m['dark'],bev=.05); o.rotation_euler=(.35,0,0)
    r=np.random.default_rng(int(abs(x)*10)+3)
    for i in range(int(w/.32)): 
        cx=x-w/2+.25+i*.32; c=[(.3,1,.8),(1,.75,.3),(.4,.7,1),(1,.4,.3)][r.integers(0,4)]; lathe([(0,.04),(.07,.03),(.08,0)],(cx,y-.18,1.03),mat('li',c,.3,emit=1.3,emitcol=c),n=14); lathe([(0,.05),(.05,.04),(.06,0)],(cx,y+.12,1.16),m['brass'],n=10)
def fin(S,out,tint=None,seed=1):
    s=bpy.context.scene; s.render.resolution_x=1152; s.render.resolution_y=768; d=30; cam((0,-d*CS,d*SN),(0,0,0),50,ortho=24); s.render.film_transparent=True; s.view_settings.exposure=.75; world((.30,.36,.46),.6)
    area((-7,-9,16),(0,0,0),9,2200,(1,.88,.74) if not tint else (.95,.96,1)); area((0,-14,9),(0,Y(5.6),4),8,1000,(1,.80,.66) if not tint else (.85,.92,1)); render(out)
    im=Image.open(out).convert('RGBA'); a=np.asarray(im).astype(np.float32); p=a[...,:3]; al=a[...,3:]/255
    if tint: # water: net of light on everything, blue-green depth, motes
        r=np.random.default_rng(seed); H,W=p.shape[:2]; yy,xx=np.mgrid[0:H,0:W].astype(np.float32); u=gaussian_filter(r.normal(0,1,(H,W)),38); v=gaussian_filter(r.normal(0,1,(H,W)),38); u*=26/u.std(); v*=26/v.std()
        pts=r.uniform((0,0),(W,H),(330,2)); from scipy.spatial import cKDTree
        dd,_=cKDTree(pts).query(np.stack([(xx+u).ravel(),((yy+v)*1.35).ravel()%H],-1),k=2); net=np.exp(-((dd[:,1]-dd[:,0])/3.6)**1.1).reshape(H,W); net=gaussian_filter(net,.9)
        p=p*np.array(tint)*(1+.24*net[...,None]); g=p.mean(-1,keepdims=True); p=g+(p-g)*1.25; p+=np.array((0,10,15))
        for _ in range(90): cx,cy,q=r.uniform(40,W-40),r.uniform(60,H-60),r.uniform(1,3.4); d_=np.hypot(xx-cx,yy-cy); p+=(np.exp(-((d_-q)/1.0)**2)*70)[...,None]*np.array((.7,1,1))
    B=np.array((10,9,22.)); q=p*al+B*(1-al); Image.fromarray(np.clip(q,0,255).astype(np.uint8)).save(out)
def start(S):
    reset(S,(1152,768)); m=mats(); bg='/tmp/work/_port.png'; return m,bg
def room_lock(S,out):
    m,bg=start(S); floor(m,(.42,.36,.28),(.10,.30,.32)); yb,yf,H=shell2(m,ports=((4.6,1.3),(19.4,1.3)))
    port(X(4.6),3.1,.95,yb,m,bg); port(X(19.4),3.1,.95,yb,m,bg)
    # a guest corner, done from a book: one armchair, one lamp, one rug, one kettle
    for i,c in enumerate(((.46,.10,.08),(.80,.62,.36),(.46,.10,.08),(.09,.24,.30))): r=2.0-.42*i; lathe([(0,.02+.006*i),(r,.02+.006*i),(r+.01,0)],(X(18.6),Y(10.6),0),mat('rg',c,.95,bump=(40,.8)),n=72)
    C=mat('ch',(.55,.16,.10),.8,bump=(40,.4),sheen=.3); cx,cy=X(18.6),Y(9.7); box((cx,cy,.42),(1.25,1.1,.5),C,bev=.16); box((cx,cy+.50,1.0),(1.3,.32,1.3),C,bev=.15)
    for s in(-1,1): box((cx+s*.62,cy,.70),(.28,1.1,.62),C,bev=.12)
    box((X(20.9),Y(10.2,.7),.7),(1.1,.9,.10),m['wood2'],bev=.04); lathe([(0,.7),(.10,.7),(.10,.1),(.35,0),(0,0)],(X(20.9),Y(10.2,.7),0),m['brass'])
    lathe([(0,0),(.22,0),(.25,.14),(.20,.30),(.06,.36),(.05,.42),(0,.43)],(X(20.7),Y(10.2,.7),.75),m['brass'],n=30); lathe([(0,.02),(.09,.02),(.12,.18),(.10,.18),(.08,.05),(0,.04)],(X(21.2),Y(10.4,.7),.75),mat('cp',(.85,.80,.70),.3,coat=.5),n=20)
    lathe([(0,0),(.32,0),(.30,.06),(.05,.10),(.05,2.5),(0,2.5)],(X(16.4),Y(9.4),0),m['brass'],n=24); lathe([(.12,3.0),(.45,2.4)],(X(16.4),Y(9.4),0),mat('sh',(.95,.72,.40),.7,emit=2.2,emitcol=(1,.70,.36)),n=30); point((X(16.4),Y(9.4)-.4,2.2),190,(1,.70,.38),.3)
    # suits on their stand, left; a bench; the hose reel
    for i,c in enumerate(((.02,.17,.20),(.42,.15,.06),(.70,.66,.56))):
        x=X(2.6+i*1.75); y=Y(8.0); M=mat('s%d'%i,c,.4,coat=.4); lathe([(0,.1),(.45,.1),(.62,.5),(.62,1.1),(.45,1.5),(.42,1.55),(0,1.55)],(x,y,0),M,n=36); ring((x,y,1.58),.42,.07,m['brass']); ring((x,y,.85),.63,.05,m['brass']); lathe([(.46*np.sin(a),.46*np.cos(a)) for a in np.linspace(.001,2.0,24)],(x,y,1.78),glass('dm%d'%i,(.75,.93,.95),gl=.5),n=40)
    box((X(3.9),Y(8.4),.05),(5.2,1.5,.14),m['wood2'],bev=.05)
    ring((X(2.6),Y(12.2),.25),.75,.12,m['red']); ring((X(2.6),Y(12.2),.48),.70,.12,m['red']); ring((X(2.6),Y(12.2),.70),.72,.12,m['red']); lathe([(0,.95),(.3,.95),(.3,0),(0,0)],(X(2.6),Y(12.2),0),m['brass'])
    box((X(6.6),Y(12.9),.32),(2.4,.8,.16),m['wood2']); [box((X(6.6)+s*.95,Y(12.9),.14),(.16,.7,.3),m['brass'],bev=.03) for s in(-1,1)]
    for x in(9.0,15.0): lathe([(0,.3),(.20,.24),(.26,0),(.20,-.24),(0,-.3)],(X(x),yb-.55,4.3),mat('lm',(1,.85,.6),.3,emit=2,emitcol=(1,.62,.28)),n=24); point((X(x),yb-1.4,3.9),120,(1,.75,.45),.4)
    fin(S,out)
def room_round(S,out):
    m,bg=start(S); floor(m,(.13,.34,.38),(.72,.52,.24)); yb,yf,H=shell2(m,ports=((4.9,1.6),(19.1,1.6))); port(X(4.9),3.1,1.25,yb,m,bg); port(X(19.1),3.1,1.25,yb,m,bg)
    # the round table with three places and no head
    x,y=0,Y(10.4); lathe([(0,.95),(2.15,.95),(2.3,.85),(2.2,.72),(.6,.62),(.45,.2),(.9,0),(0,0)],(x,y,0),m['wood2'],n=80); ring((x,y,.92),2.27,.07,m['brass']); lathe([(0,.97),(1.5,.97),(1.52,.95)],(x,y,0),mat('ch',(.02,.07,.16),.2,coat=1),n=64)
    r=np.random.default_rng(4); st=mat('st',(1,.9,.6),.3,emit=8,emitcol=(1,.85,.55))
    for _ in range(34): a,q=r.uniform(0,2*np.pi),1.4*np.sqrt(r.random()); lathe([(0,.03),(.03,0)],(x+q*np.cos(a),y+q*np.sin(a),.98),st,n=8,scale=r.uniform(.5,1.4))
    tube([(x-1.1+2.2*t,y-.5+.7*t+.35*np.sin(t*4),1.0) for t in np.linspace(0,1,30)],.022,mat('ln',(.4,1,.9),.3,emit=5,emitcol=(.4,1,.85)))
    for a,c in((-np.pi/2,(.02,.17,.20)),(np.pi/6,(.42,.15,.06)),(5*np.pi/6,(.75,.70,.60))): px,py=x+3.15*np.cos(a),y+2.75*np.sin(a); lathe([(0,.55),(.45,.52),(.52,.42),(.40,.30),(.12,.24),(.12,.08),(.36,0),(0,0)],(px,py,0),mat('se',c,.5,coat=.3),n=30); ring((px,py,.46),.50,.045,m['brass'])
    console(X(3.4),8.0,3.6,m); console(X(20.6),8.0,3.6,m); coral(X(2.0),12.8,1.25,(1,.35,.25),3); coral(X(22.0),12.7,1.25,(1,.62,.25),9); coral(X(8.0),6.3,.7,(.85,.35,.75),5); coral(X(16.0),6.3,.7,(.35,.9,.75),6)
    point((X(2.0),Y(12.2),1.6),45,(1,.45,.3),.3); point((X(22),Y(12.2),1.6),45,(1,.65,.3),.3); point((x,y-.6,2.6),180,(.5,.9,1),.5); fin(S,out,(.80,.95,1.0),2)
def room_heart(S,out):
    m,bg=start(S); floor(m,(.10,.24,.30),(.55,.35,.16)); yb,yf,H=shell2(m,top=False)
    x,y=0,Y(8.4); 
    for rr,z,w in((2.5,.15,.20),(2.1,.45,.14)): ring((x,y,z),rr,w,m['brass'])
    for a in np.linspace(0,2*np.pi,9)[:-1]: # cage
        P=[(x+rr*np.cos(a),y+rr*np.sin(a),z) for rr,z in((2.4,.1),(2.15,1.2),(1.9,2.5),(1.1,3.6),(.35,4.1))]; tube(P,.09,m['brass'])
    lathe([(0,4.4),(.5,4.35),(.6,4.1),(.4,3.95),(0,3.9)],(x,y,0),m['wood2']); tube([(x,y,4.3),(x,y+.9,5.4),(x,yb-.4,5.7)],.24,m['wood2'])
    H1=mat('ht',(.55,.16,.20),.4,emit=.12,emitcol=(1,.30,.25),noise=(4,(.85,.45,.35)),sss=.3); f=F((-1.6,-1.6,-.2),(1.6,1.6,3.6),70); r=np.random.default_rng(3); f.add(f.ell((0,0,1.7),(1.05,1.0,1.25)),.1)
    for _ in range(26): a,b=r.uniform(0,2*np.pi),r.uniform(-1,1); q=np.sqrt(1-b*b); f.add(f.ell((1.0*q*np.cos(a),.95*q*np.sin(a),1.7+1.2*b),(.30,.30,.30)),.10)
    o=f.mesh('heart',H1); o.location=(x,y,0); point((x,y-1.9,1.8),70,(1,.45,.35),.4)
    cr=mat('ck',(.05,.02,.03),.6); tube([(x-.55+.10*np.sin(i*1.9),y-1.20+.02*i,2.6-.16*i) for i in range(10)],.03,cr)
    for s,x2 in((-1,4.0),(1,20.0)): tube([(x+s*2.4,y,.5),(X(x2)-s*0,y,.5),(X(x2),yb-.6,.8),(X(x2),yb-.6,4.6)],.20,m['wood2']); [ring((X(x2),yb-.6,z),.24,.05,m['brass']) for z in(1.4,2.8,4.2)]
    # intake, right; log drum, left
    ix,iy=X(20.6),Y(10.6); lathe([(0,.1),(1.0,.1),(1.15,.5),(1.05,1.3),(.75,1.7),(.6,1.7),(.6,1.4),(0,1.4)],(ix,iy,0),m['wood2'],n=50); ring((ix,iy,1.68),.70,.09,m['brass']); [tube([(ix-.55+i*.22,iy-.5,1.72),(ix-.55+i*.22,iy+.5,1.72)],.035,m['iron']) for i in range(6)]
    fr=mat('fr',(.75,.9,1),.5); 
    for _ in range(130): a,q=r.uniform(0,2*np.pi),.75+abs(r.normal(0,.28)); lathe([(0,.10),(.06,.05),(.09,0)],(ix+q*np.cos(a),iy+q*np.sin(a),max(0,1.62-(q-.75)*2.4)),fr,n=6,scale=r.uniform(.4,1.2))
    dx,dy=X(3.6),Y(10.6); box((dx,dy,.5),(2.4,1.2,1.0),m['wood2'],bev=.1); o=lathe([(0,.95),(.42,.95),(.45,.9),(.45,-.9),(.42,-.95),(0,-.95)],(0,0,0),m['cream'],n=40); o.rotation_euler=(0,math.radians(90),0); o.location=(dx,dy-.05,1.25)
    tube([(dx-.85+1.7*t,dy-.50,1.33+.05*np.sin(t*50)*(t<.8)+(.0 if t<.8 else 0)) for t in np.linspace(0,1,160)],.018,m['red']); [box((dx+s*1.05,dy,1.25),(.14,.9,.7),m['brass'],bev=.05) for s in(-1,1)]
    coral(X(2.0),13.4,1.1,(.95,.35,.55),12); coral(X(22.2),13.3,1.1,(.40,.75,.95),14); console(X(8.0),13.0,2.6,m); console(X(16.4),13.0,2.6,m)
    fin(S,out,(.78,.93,1.02),5)
def hship(o=(0,0,0),lit=True):
    """a fat brass-ribbed fish of a ship, all windows"""
    m=mats(); root=bpy.data.objects.new('hs',None); bpy.context.collection.objects.link(root); pre=set(bpy.context.collection.objects)
    H=mat('hull',(.05,.30,.33),.35,coat=.5,noise=(1.5,(.03,.18,.22)),bump=(8,.15)); pr=[(0,3.2),(.55,3.0),(1.15,2.3),(1.5,1.2),(1.55,0),(1.3,-1.3),(.85,-2.4),(.45,-3.1),(.6,-3.4),(0,-3.3)]
    o1=lathe(pr,(0,0,0),H,n=72); 
    for r,z in((1.16,2.3),(1.52,1.2),(1.57,0),(1.33,-1.3),(.87,-2.4)): ring((0,0,z),r,.06,m['brass'])
    W=mat('win',(1,.62,.25) if lit else (.10,.13,.20),.2,emit=1.5 if lit else .02,emitcol=(1,.55,.18))
    for z,r,n in((1.75,1.35,12),(.6,1.56,14),(-.65,1.47,14)):
        for a in np.linspace(0,2*np.pi,n+1)[:-1]: lathe([(0,.13),(.09,.09),(.13,0),(.09,-.09),(0,-.13)],((r-.05)*np.cos(a),(r-.05)*np.sin(a),z),W,n=20)
    for a in np.linspace(0,2*np.pi,5)[:-1]+.4: # fins
        P=[(1.2*np.cos(a),1.2*np.sin(a),-1.3),(2.6*np.cos(a),2.6*np.sin(a),-2.6),(2.4*np.cos(a),2.4*np.sin(a),-3.6),(.6*np.cos(a),.6*np.sin(a),-2.7)]; q=mesh('fin',P,[[0,1,2,3]],m['wood2'],smooth=False); q.modifiers.new('s','SOLIDIFY').thickness=.10; tube(P[:3],.06,m['brass'])
    lathe([(.75*np.sin(a),2.75+.75*np.cos(a)) for a in np.linspace(.001,1.9,24)],(0,0,0),glass('nose',(.7,.95,1),gl=.5),n=48)
    for ob in list(bpy.context.collection.objects):
        if ob not in pre: ob.parent=root
    root.location=o; return root
def tug(o=(0,0,0)):
    m=mats(); Y_=mat('yl',(.72,.40,.05),.45,noise=(1.6,(.45,.20,.04)),bump=(10,.3)); root=bpy.data.objects.new('tg',None); bpy.context.collection.objects.link(root); pre=set(bpy.context.collection.objects)
    box((0,0,0),(1.5,1.1,.9),Y_,bev=.14); box((.25,0,.75),(.8,.8,.7),mat('cb',(.78,.70,.52),.5),bev=.12); box((.66,0,.82),(.06,.62,.36),mat('w',(1,.85,.5),.2,emit=1.6,emitcol=(1,.6,.25)),bev=.03); lathe([(0,.9),(.16,.9),(.16,0),(0,0)],(-.35,0,.45),m['red'],n=24)
    for s in(-1,1): o1=lathe([(0,.8),(.30,.7),(.36,-.6),(.28,-.8),(0,-.7)],(0,0,0),m['iron'],n=28); o1.rotation_euler=(0,math.radians(90),0); o1.location=(-.2,s*.78,-.1)
    tube([(-.75,0,.1),(-1.1,0,.1)],.09,m['brass'])
    for ob in list(bpy.context.collection.objects):
        if ob not in pre: ob.parent=root
    root.location=o; return root
def scene_adrift(S,out,lit=False,tow=False):
    W,H=1280,800; reset(S,(W,H),True); world((.12,.12,.26),.45); bpy.context.scene.view_settings.exposure=.35; r=hship(lit=lit)
    if tow:
        r.rotation_euler=(math.radians(12),math.radians(74),math.radians(20)); r.location=(-1.3,.5,-.2); t=tug((4.7,-1.6,1.1)); t.rotation_euler=(0,math.radians(-8),math.radians(-42)); m=mat('cb',(.95,.72,.35),.4,emit=1.2)
        a=np.array((3.8,-1.25,1.0)); b=np.array((1.7,.0,.55)); tube([tuple(a*(1-q)+b*q+np.array((0,0,-.35*np.sin(q*np.pi)))) for q in np.linspace(0,1,30)],.03,m); cam((2.0,-14.8,4.2),(.9,0,.25),46)
    else: r.rotation_euler=(math.radians(18),math.radians(58),math.radians(-24)); r.location=(.6,0,-.1); cam((0,-13.0,3.2),(-.4,0,.1),48)
    area((-9,-7,9),(0,0,0),4,3400,(1,.80,.58)); area((9,6,3),(0,0,0),5,1900,(.50,.55,1)); area((3,-9,-4),(0,0,0),5,260,(.5,.9,1)); render('/tmp/work/_h.png')
    bg=stars_bg(W,H,31 if tow else 17,[(8,14,40),(18,44,88),(40,110,130),(230,150,120)]); comp('/tmp/work/_h.png',bg,out,.5)
def scene_way(S,out):
    """Wick, in the road, the size of a doorway against everything"""
    W,H=1280,800; reset(S,(W,H),True); world((.10,.10,.2),.4); wick(); bpy.context.scene.view_settings.exposure=.5; cam((1.0,-11.5,.5),(-1.4,0,-.1),58); area((-3,-4,3),(0,0,-.2),2,300,(1,.85,.65)); area((4,2,1),(0,0,0),2,300,(.6,.6,1)); render('/tmp/work/_v.png')
    bg=stars_bg(W,H,44,[(8,8,30),(22,24,74),(84,60,140),(240,170,130)]); yy,xx=np.mgrid[0:H,0:W].astype(np.float32); r=np.random.default_rng(9)
    # the thing it was standing in front of: a tear across the lane, thin and very bright
    u=(xx-250)/900; base=560-330*u+34*np.sin(u*6)+gaussian_filter(r.normal(0,1,(1,W)),(0,14)).repeat(H,0)*90; d=np.abs(yy-base); w=np.clip(np.sin(np.clip(u,0,1)*np.pi),0,1); bg+=np.array((190,235,255.))*(w*(np.exp(-d/2.2)*1.2+np.exp(-d/26)*.42))[...,None]+np.array((255,140,170.))*(w*np.exp(-d/70)*.28)[...,None]
    comp('/tmp/work/_v.png',np.clip(bg,0,255),out,.6)
def scene_tow(S,out): scene_adrift(S,out,True,True)
def scene_lit(S,out): scene_adrift(S,out,True)
if __name__=='__main__': globals()[sys.argv[1]](int(sys.argv[2]),sys.argv[3])
