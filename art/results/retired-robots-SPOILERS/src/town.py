import sys; sys.path.insert(0,'/tmp/work/art3d')
from reach import *
def face(z,y,r,m,eyes=.13,smile=1,dark=None):
    D=dark or mat('ink',(.03,.025,.03),.5)
    for s in(-1,1): lathe([(0,.075),(.05,.05),(.065,0),(.05,-.05),(0,-.075)],(s*eyes,y,z+.05),D,n=20); lathe([(0,.018),(.018,0),(0,-.018)],(s*eyes+.02,y-.065,z+.085),mat('gl',(1,1,1),.3,emit=4),n=10)
    tube([(.085*np.cos(a),y-.02,z-.07-smile*.045*np.sin(a)) for a in np.linspace(0,np.pi,12)],.014,D)
def limb(pts,r,m,B,S_=None):
    tube(pts,r,m)
    for p in pts[1:-1]: lathe([(0,r*1.5),(r*1.35,r*.9),(r*1.6,0),(r*1.35,-r*.9),(0,-r*1.5)],p,B,n=20)
    if S_:
        e=np.array(pts[-1]); lathe([(0,.09),(.10,.07),(.12,0),(.10,-.07),(0,-.09)],e,B,n=20)
        for a in(-.7,0,.7): tube([(e+np.array((.10*np.sin(a),-.05,-.05))).tolist(),(e+np.array((.13*np.sin(a),-.12,-.18))).tolist()],.032,S_)
def towner(who,step=0):
    B=mat('brass',(.72,.48,.20),.30,metal=1,bump=(30,.12)); D=mat('rub',(.05,.045,.05),.7,bump=(30,.4)); S_=mat('steel',(.50,.52,.56),.35,metal=1,bump=(24,.25)); k=.20 if step else 0
    if who=='doris': # once a telephone exchange
        W=mat('wal',(.20,.075,.03),.35,coat=.6,noise=(4,(.11,.04,.015)),bump=(6,.3)); C=mat('cr',(.90,.80,.60),.4,coat=.4); P=mat('plum',(.36,.10,.20),.8,sheen=.4,bump=(40,.4))
        lathe([(0,-.42),(.44,-.45),(.52,-.62),(.50,-1.3),(.62,-1.75),(.80,-2.45),(.78,-2.55),(0,-2.5)],(0,.08,0),P,n=60); ring((0,.08,-2.48),.80,.045,B)
        box((0,-.12,-.98),(1.0,.62,.92),W,bev=.10); r=np.random.default_rng(4); L=[mat('l%d'%i,c,.3,emit=2.2,emitcol=c) for i,c in enumerate(((1,.7,.3),(.4,1,.7),(1,.4,.3)))]
        for i in range(6):
            for j in range(4):
                p=(-.36+i*.145,-.45,-.68-j*.16); lathe([(0,.045),(.04,.03),(.045,0),(0,-.045)],p,B if r.random()<.72 else L[r.integers(0,3)],n=12)
        for a,b,c in((0,3,(.75,.10,.08)),(1,5,(.85,.62,.15)),(2,4,(.15,.45,.55))): x0,x1=-.36+a*.145,-.36+b*.145; tube([(x0+(x1-x0)*t,-.52-.16*np.sin(np.pi*t),-.68-.16*(a%3)-.42*np.sin(np.pi*t)-.05*t) for t in np.linspace(0,1,24)],.024,mat('cd%d'%a,c,.5))
        tube([(0,.05,-.45),(0,.05,-.16)],.09,B); lathe([(0,.46),(.26,.42),(.40,.26),(.44,.05),(.38,-.14),(.22,-.24),(0,-.26)],(0,.04,.12),C,n=56); face(.10,-.385,0,C,.145)
        for s in(-1,1): lathe([(0,.028),(.055,0),(0,-.028)],(s*.25,-.31,.0),mat('ck',(.95,.42,.34),.6),n=16)
        tube([(.47*np.cos(a),.04,.14+.50*np.sin(a)) for a in np.linspace(-.15,np.pi+.15,30)],.045,D)
        for s in(-1,1): o=lathe([(0,.07),(.15,.06),(.17,0),(.15,-.06),(0,-.07)],(0,0,0),B,n=28); o.rotation_euler=(0,math.radians(90),0); o.location=(s*.46,.02,.10)
        tube([(-.46,-.05,.02),(-.44,-.32,-.08),(-.22,-.46,-.12)],.018,B); lathe([(0,.05),(.05,0),(0,-.05)],(-.20,-.47,-.12),D,n=12)
        for a in np.linspace(0,2*np.pi,9)[:-1]: lathe([(0,.11),(.10,.06),(.13,0),(.10,-.06),(0,-.11)],(.17*np.cos(a),.12+.12*np.sin(a),.62+.04*np.cos(3*a)),mat('hr',(.62,.60,.62),.4,metal=.6),n=16)
        for s in(-1,1): limb([(s*.50,.05,-.66),(s*.78,-.05+s*k*.6,-1.12),(s*.62,-.42+s*k,-1.40)],.06,S_,B,S_); box((s*.24,-.28+s*k,-2.78),(.26,.46,.14),D,bev=.05); tube([(s*.24,0,-2.4),(s*.24,-.1+s*k,-2.72)],.07,S_)
    if who=='monday': # once a works alarm: two bells, a hammer, a clock for a chest
        G=mat('gr',(.09,.20,.13),.4,coat=.4,noise=(3,(.05,.13,.08))); C=mat('cr',(.92,.86,.68),.35,emit=.5,emitcol=(1,.88,.62)); R=mat('rd',(.55,.07,.04),.4)
        o=lathe([(0,.34),(.72,.34),(.80,.24),(.80,-.24),(.72,-.34),(0,-.34)],(0,0,0),G,n=72); o.rotation_euler=(math.radians(90),0,0); o.location=(0,.05,-1.05)
        o=lathe([(0,0),(.66,0)],(0,0,0),C,n=60); o.rotation_euler=(math.radians(90),0,0); o.location=(0,-.30,-1.05); tube([(.70*np.cos(a),-.30,-1.05+.70*np.sin(a)) for a in np.linspace(0,2*np.pi,60)],.05,B)
        for h in range(12): a=h*np.pi/6; q=.05 if h%3 else .10; tube([((.58-q)*np.sin(a),-.315,-1.05+(.58-q)*np.cos(a)),(.58*np.sin(a),-.315,-1.05+.58*np.cos(a))],.016 if h%3 else .026,D)
        tube([(0,-.33,-1.05),(0,-.33,-1.42)],.028,D); tube([(0,-.34,-1.05),(0,-.34,-.55)],.020,D); lathe([(0,.05),(.05,0),(0,-.05)],(0,-.34,-1.05),R,n=14)
        tube([(0,.05,-.28),(0,.05,-.10)],.10,B); box((0,.03,.13),(.62,.46,.46),G,bev=.12); box((0,-.20,.12),(.48,.05,.33),C,bev=.04); face(.12,-.235,0,C,.125,-1)
        for s in(-1,1): tube([(s*.05,-.25,.245),(s*.20,-.25,.275)],.022,D)
        for s in(-1,1): lathe([(0,.30),(.16,.27),(.27,.14),(.30,0),(.33,-.02),(.30,-.04)],(s*.30,.05,.50),B,n=44); tube([(s*.22,.05,.32),(s*.30,.05,.54)],.03,S_)
        tube([(0,.0,.35),(0,-.02,.78)],.022,S_); lathe([(0,.08),(.07,.05),(.08,0),(.07,-.05),(0,-.08)],(0,-.02,.80),R,n=18)
        for s in(-1,1): limb([(s*.78,.05,-.80),(s*1.04,-.02+s*k*.6,-1.30),(s*.92,-.32+s*k,-1.75)],.08,S_,B,S_); y=s*k*1.6; limb([(s*.32,.05,-1.72),(s*.34,y*.4-.03,-2.25),(s*.34,y,-2.70)],.09,S_,B); box((s*.34,y-.08,-2.84),(.36,.58,.17),G,bev=.05)
    if who=='nineteen': # an audit unit, still in service: a grey cabinet with a stamp
        G=mat('gy',(.30,.33,.37),.45,coat=.25,noise=(3,(.22,.25,.29)),bump=(12,.15)); C=mat('cr',(.86,.86,.80),.4); U=mat('bl',(.07,.14,.32),.5)
        box((0,.05,-1.22),(.92,.74,1.75),G,bev=.05)
        for i in range(4): z=-.56-i*.42; box((0,-.335,z),(.80,.05,.36),G,bev=.03); box((0,-.375,z+.06),(.26,.02,.11),C,bev=.01); tube([(-.12,-.38,z-.07),(-.10,-.44,z-.09),(.10,-.44,z-.09),(.12,-.38,z-.07)],.020,B)
        box((.30,-.36,-1.78),(.16,.16,.02),C,bev=0) # one sheet sticking out
        tube([(0,.05,-.36),(0,.05,-.18)],.07,S_); box((0,.0,.08),(.66,.48,.48),G,bev=.07); box((0,-.235,.09),(.54,.04,.34),mat('scr',(.04,.07,.10),.2,coat=1),bev=.03)
        E_=mat('eye',(.55,.90,1),.3,emit=3.5,emitcol=(.45,.80,1))
        for s in(-1,1): box((s*.13,-.265,.12),(.09,.02,.12),E_,bev=.02)
        tube([(-.08,-.265,-.01),(.08,-.265,-.01)],.013,E_); box((0,-.02,.36),(.80,.62,.05),U,bev=.02); box((0,.02,.46),(.54,.42,.18),U,bev=.06); box((0,-.20,.46),(.16,.03,.12),B,bev=.02)
        for s in(-1,1): limb([(s*.50,.05,-.62),(s*.76,-.05+s*k*.6,-1.08),(s*.60,-.42+s*k,-1.36)],.055,S_,B,S_); y=s*k*1.6; limb([(s*.24,.05,-2.08),(s*.25,y*.4-.03,-2.42),(s*.25,y,-2.74)],.065,S_,B); box((s*.25,y-.07,-2.85),(.26,.48,.13),D,bev=.04)
        lathe([(0,.16),(.05,.15),(.06,.06),(.03,.02),(.05,-.06),(.12,-.09),(.12,-.14),(0,-.14)],(.62,-.52+k,-1.50),mat('wd',(.35,.12,.05),.4,coat=.5),n=20); box((-.60,-.58-k,-1.42),(.44,.05,.58),mat('cb',(.42,.24,.10),.6),bev=.02).rotation_euler=(.5,0,.2)
import crew
_b=crew.build
crew.build=lambda who,step=0: towner(who,step) if who in('doris','monday','nineteen') else _b(who,step)
# rooms
def trees(x,ty,s,c1,seed): # a tree made of what was to hand: pipe and tin
    y=Y(ty); tr=mat('tr',(.32,.20,.12),.6); lf=mat('lf%d'%seed,c1,.5,coat=.3,noise=(3,tuple(np.array(c1)*.55))); r=np.random.default_rng(seed); tube([(x,y,0),(x+.05,y,.6*s),(x-.03,y,1.3*s)],.11*s,tr)
    for _ in range(90): a,b=r.uniform(0,2*np.pi),r.uniform(-1,1); q=np.sqrt(1-b*b); o=lathe([(0,.02),(.26*s,0),(0,-.02)],(0,0,0),lf,n=7); o.location=(x+.72*s*q*np.cos(a),y+.62*s*q*np.sin(a),1.85*s+.62*s*b); o.rotation_euler=(r.uniform(-.9,.9),r.uniform(-.9,.9),0)
def flowers(x,ty,w,d,n,seed):
    r=np.random.default_rng(seed); g=mat('gs',(.07,.24,.08),.6); cs=[mat('f%d'%i,c,.6) for i,c in enumerate(((.85,.20,.30),(.95,.70,.15),(.80,.75,.95),(.95,.45,.15)))]
    for _ in range(n): cx,cy=x+r.uniform(-w,w)/2,Y(ty)+r.uniform(-d,d)/2; h=r.uniform(.2,.4); tube([(cx,cy,0),(cx,cy,h)],.018,g); c=cs[r.integers(0,4)]; [lathe([(0,.03),(.05,0),(0,-.03)],(cx+.065*np.cos(a),cy+.065*np.sin(a),h+.02),c,n=8) for a in np.linspace(0,2*np.pi,6)[:-1]]
def bench(x,ty,m,w=1.9): y=Y(ty); [box((x,y+q*.16,.45),(w,.13,.06),m['wood'],bev=.02) for q in(-1,0,1)]; [box((x,y+.30,.68+q*.17),(w,.05,.12),m['wood'],bev=.02) for q in(0,1)]; [tube([(x+s*w*.42,y-.2,0),(x+s*w*.42,y-.2,.44),(x+s*w*.42,y+.28,.46),(x+s*w*.42,y+.33,.95)],.035,m['iron']) for s in(-1,1)]
def tm():
    m=mats(); m['wood']=mat('wd',(.34,.15,.06),.5,coat=.3,noise=(4,(.20,.08,.03))); m['wood2']=mat('wd2',(.40,.19,.08),.5,coat=.3,noise=(4,(.26,.11,.04))); m['cream']=mat('cr',(.86,.76,.56),.6,bump=(20,.1)); m['wall']=mat('wa',(.74,.56,.36),.7,noise=(1.2,(.62,.44,.27)),bump=(10,.15)); return m
def facade(x,w,h,m,wallm,roofm,yb,sign):
    box((x,yb+.3,h/2),(w,.6,h),wallm,bev=.05); box((x,yb+.1,h+.05),(w+.4,1.1,.22),roofm,bev=.05); box((x,yb-.05,h*.5+.0),(.0,.0,.0),wallm) if 0 else None
    box((x,yb-.03,1.25),(1.75,.12,2.5),m['wood2'],bev=.05); 
    for s in(-1,1): box((x+s*.42,yb-.10,1.2),(.78,.10,2.3),roofm,bev=.05); lathe([(0,.06),(.05,.0),(0,-.06)],(x+s*.12,yb-.19,1.15),m['brass'],n=14)
    W=mat('win',(1,.74,.36),.3,emit=1.1,emitcol=(1,.62,.26))
    for s in(-1,1): 
        cx=x+s*w*.34; box((cx,yb-.03,1.7),(w*.20,.10,1.15),m['wood2'],bev=.04); box((cx,yb-.09,1.7),(w*.17,.06,.98),W,bev=.02); box((cx,yb-.13,1.7),(.05,.04,.98),m['wood2'],bev=0); box((cx,yb-.13,1.7),(w*.17,.04,.05),m['wood2'],bev=0); box((cx,yb-.28,1.05),(w*.21,.32,.16),m['wood'],bev=.04)
        r=np.random.default_rng(int(abs(cx)*9)+50); [lathe([(0,.05),(.07,0),(0,-.05)],(cx+r.uniform(-.1,.1)*w,yb-.30,1.20+r.uniform(0,.1)),mat('gf%d'%i,((.85,.20,.30),(.95,.70,.15),(.80,.75,.95))[i%3],.6),n=9) for i in range(14)]
    if sign=='cup':
        for i in range(9): box((x-w*.5+w/9*(i+.5),yb-.45,2.95-.0),(w/9-.01,.95,.07),mat('aw%d'%(i%2),(.62,.09,.08) if i%2 else (.92,.84,.66),.7),bev=.01).rotation_euler=(.42,0,0)
    else:
        lathe([(0,.40),(.18,.36),(.30,.16),(.34,0),(.38,-.04)],(x,yb-.25,h-.75),m['brass'],n=40); tube([(x,yb-.25,h-.4),(x,yb-.25,h+.1)],.04,m['iron'])
def finish(S,out,warm=1.,exp=.75):
    s=bpy.context.scene; s.render.resolution_x=1152; s.render.resolution_y=768; d=30; cam((0,-d*CS,d*SN),(0,0,0),50,ortho=24); s.render.film_transparent=True; s.view_settings.exposure=exp; world((.36,.34,.44),.6)
    area((-8,-8,14),(0,0,0),6,2500*warm,(1,.80,.55)); area((0,-14,9),(0,Y(5.6),4),8,950,(1,.82,.66)); render(out)
    im=Image.open(out).convert('RGBA'); a=np.asarray(im).astype(np.float32); al=a[...,3:]/255; return a[...,:3],al
def room_green(S,out):
    reset(S,(1152,768)); m=tm(); x0,x1=X(.8),X(23.2); yb=Y(5.6); yf=Y(14.6)
    g=mat('gr',(.16,.30,.08),.95,noise=(2.2,(.09,.21,.05)),bump=(60,.9)); box((0,(yb+yf)/2,-.16),(x1-x0,yb-yf,.3),g,bev=.05); pv=[mat('pv%d'%i,tuple(np.array((.60,.44,.28))*k),.7,bump=(14,.3)) for i,k in enumerate((.85,.95,1.05))]; r=np.random.default_rng(2)
    zz=[0]
    def path(pts,w):
        for (ax,ay),(bx,by) in zip(pts[:-1],pts[1:]):
            L=math.hypot(bx-ax,by-ay); n=int(L/.42); zz[0]+=.012
            for i in range(n+1):
                for q in np.arange(-w/2+.21,w/2,.42): t=i/max(n,1); nx,ny=-(by-ay)/L,(bx-ax)/L; box((ax+(bx-ax)*t+nx*q,ay+(by-ay)*t+ny*q,zz[0]),(.39,.39,.07),pv[r.integers(0,3)],rz=math.atan2(by-ay,bx-ax)+r.normal(0,.03),bev=.05)
    path([(X(5),yb-.2),(X(5),Y(11.6)),(X(9.4),Y(12.6))],1.6); path([(X(19),yb-.2),(X(19),Y(11.6)),(X(14.6),Y(12.6))],1.6); path([(X(12),Y(12.0)),(X(12),Y(16.4))],2.2); path([(X(9.2),Y(12.6)),(X(14.8),Y(12.6))],1.7)
    # bandstand
    bx,by=0,Y(9.0); lathe([(0,.42),(2.55,.42),(2.6,.36),(2.6,0),(0,0)],(bx,by,0),m['cream'],n=8); lathe([(0,.45),(2.35,.45)],(bx,by,0),m['wood2'],n=8); ro=mat('ro',(.10,.30,.32),.4,coat=.4)
    for i in range(8):
        a=(i)*np.pi/4; p=(bx+2.35*np.cos(a),by+2.35*np.sin(a)); tube([(p[0],p[1],.4),(p[0],p[1],2.9)],.07,m['cream']); a2=a+np.pi/4; q=(bx+2.35*np.cos(a2),by+2.35*np.sin(a2))
        if i not in(5,6): tube([(p[0],p[1],1.05),(q[0],q[1],1.05)],.045,m['cream']); [tube([(p[0]+(q[0]-p[0])*t,p[1]+(q[1]-p[1])*t,.45),(p[0]+(q[0]-p[0])*t,p[1]+(q[1]-p[1])*t,1.05)],.022,m['cream']) for t in np.linspace(.12,.88,6)]
        tube([(p[0]+(q[0]-p[0])*t,p[1]+(q[1]-p[1])*t,2.75-.22*np.sin(np.pi*t)) for t in np.linspace(0,1,14)],.03,m['brass'])
        for t in(.25,.5,.75): b=(p[0]+(q[0]-p[0])*t,p[1]+(q[1]-p[1])*t,2.65-.22*np.sin(np.pi*t)); lathe([(0,.07),(.06,.03),(.07,0),(.05,-.06),(0,-.08)],b,mat('bulb',(1,.75,.35),.3,emit=2.4,emitcol=(1,.62,.25)),n=12)
    lathe([(0,4.1),(.12,4.0),(.5,3.65),(1.4,3.2),(2.75,2.9),(2.8,2.8),(2.6,2.8),(0,3.0)],(bx,by,0),ro,n=8); lathe([(0,.25),(.10,.18),(.13,.05),(.05,0),(0,0)],(bx,by,4.08),m['brass'],n=20)
    for i,(c,h) in enumerate((((.72,.48,.20),.7),((.45,.07,.05),1.0),((.72,.48,.20),.6))): x=-.9+i*.9; tube([(x,by-.3,.45),(x,by-.3,.45+h)],.03,m['iron']); box((x,by-.35,.5+h),(.5,.04,.36),m['wood'],bev=.02).rotation_euler=(-.5,0,0)
    facade(X(5),6.2,3.9,m,m['wall'],mat('rf',(.42,.11,.07),.6),yb,'cup'); facade(X(19),6.2,3.9,m,mat('bw',(.44,.12,.08),.7,noise=(3,(.32,.08,.05))),mat('rf2',(.16,.20,.24),.6),yb,'bell')
    # the sun: a lamp on a rail, always at about four in the afternoon
    tube([(x0+.2+ (x1-x0-.4)*t,yb+.9,3.0+2.35*np.sin(np.pi*(.12+.76*t))) for t in np.linspace(0,1,60)],.05,m['iron']); sx=X(14.6); o=lathe([(.60*np.sin(a),.60*np.cos(a)) for a in np.linspace(.001,np.pi-.001,30)],(sx-.4,yb+.7,5.05),mat('sun',(1,.72,.28),.4,emit=1.7,emitcol=(1,.60,.20)),n=50); ring((0,0,0),.72,.05,m['brass']); h=bpy.context.collection.objects[-1]; h.rotation_euler=(math.radians(90),0,0); h.location=(sx-.4,yb+.7,5.05); point((sx-.4,yb-.8,4.6),500,(1,.70,.36),.5)
    trees(X(1.9),8.2,1.0,(.16,.34,.10),1); trees(X(22.1),8.0,1.05,(.45,.24,.06),2); trees(X(2.0),13.6,1.1,(.40,.10,.06),3); trees(X(22.0),13.5,1.1,(.16,.34,.10),4); bench(X(7.0),13.7,m); bench(X(17.0),13.7,m); flowers(X(8.2),7.0,1.8,.8,34,1); flowers(X(15.8),7.0,1.8,.8,34,2); flowers(X(3.0),11.2,1.4,1.0,28,3); flowers(X(21.0),11.2,1.4,1.0,28,4)
    # shuffleboard
    box((X(20.7),Y(9.5),.0),(1.2,1.9,.06),mat('sb',(.62,.52,.40),.5),bev=.02); [box((X(20.7),Y(9.5)+q,.05),(1.0,.03,.02),m['red'],bev=0) for q in(-.8,-.4,.4,.8)]; [lathe([(0,.10),(.12,.10),(.13,0)],(X(20.7)+a,Y(9.5)+b,.04),mat('pk%d'%i,c,.4,coat=.5),n=20) for i,(a,b,c) in enumerate(((.2,.55,(.6,.08,.06)),(-.25,.1,(.08,.25,.45)),(.1,-.6,(.08,.25,.45))))]
    for s in(-1,1): 
        for sx2 in np.linspace(2.0,x1,2): pass
        fx=np.arange(1.4,x1,.45); [box((s*q,yf-.02,.28),(.12,.06,.62),m['cream'],bev=.02) for q in fx]; box((s*(1.3+x1)/2,yf-.0,.42),(x1-1.3,.05,.07),m['cream'],bev=.01)
    p,al=finish(S,out,1.15); sk=stars_bg(1152,768,12,[(12,14,46),(26,34,92),(86,60,130),(210,120,110)])
    q=p*al+sk*(1-al); yy,xx=np.mgrid[0:768,0:1152]; edge=(yy>705)&(np.abs(xx-576)>70); Image.fromarray(np.clip(q,0,255).astype(np.uint8)).save(out)
def floorw(m,c,yb,yf,x0,x1,seed=1):
    r=np.random.default_rng(seed); T=[mat('b%d'%i,tuple(np.array(c)*k),.45,coat=.35,noise=(5,tuple(np.array(c)*k*.7))) for i,k in enumerate((.8,.92,1.04,1.16))]; box((0,(yb+yf)/2,-.2),(x1-x0,yb-yf,.2),m['dark'],bev=0); y=yf
    while y<yb-.05:
        w=min(.42,yb-y); x=x0-r.uniform(0,2)
        while x<x1: L=r.uniform(1.8,3.4); a,b=max(x,x0),min(x+L,x1); (b-a>.05) and box(((a+b)/2,y+w/2,-.07),(b-a-.02,w-.02,.14),T[r.integers(0,4)],bev=.012); x+=L
        y+=.42
def walls(m,wallm,yb,yf,x0,x1):
    H=(5.6-.75)/CS; box((0,yb+.2,H/2),(x1-x0,.35,H),wallm,bev=0); box((0,yb-.03,.62),(x1-x0,.14,1.24),m['wood2'],bev=.02); box((0,yb-.12,1.26),(x1-x0,.18,.09),m['wood'],bev=.02); box((0,yb-.2,H-.02),(x1-x0+.3,.6,.24),m['wood'],bev=.04)
    for x in np.linspace(x0+.4,x1-.4,23): box((x,yb-.12,.62),(.06,.05,1.1),m['wood'],bev=.01)
    for s in(-1,1): box((s*(x1+.12),(yb+yf)/2,.14),(.28,yb-yf+.6,.55),m['wood2']); L=x1-1.1; box((s*(1.1+L/2),yf-.12,.14),(L+.2,.28,.55),m['wood2']); box((s*1.2,(yf+Y(16.4))/2,.05),(.16,yf-Y(16.4),.38),m['wood2'])
    box((0,(yf+Y(16.3))/2,-.12),(2.2,yf-Y(16.3),.2),m['wood2'],bev=.02); return H
def table(x,ty,m,cloth):
    y=Y(ty); lathe([(0,.82),(.95,.82),(1.0,.78),(1.0,.55),(.97,.55),(.95,.76),(0,.76)],(x,y,0),cloth,n=48); lathe([(0,.7),(.09,.7),(.09,.12),(.4,0),(0,0)],(x,y,0),m['wood'],n=24)
    for a in(.4,np.pi-.4): cx,cy=x+1.45*np.cos(a),y-.15; lathe([(0,.50),(.34,.50),(.36,.44),(.10,.38),(.08,.1),(.28,0),(0,0)],(cx,cy,0),m['red'],n=26)
    lathe([(0,0),(.10,0),(.13,.22),(.06,.28),(.05,.30),(0,.28)],(x,y,.83),mat('vs',(.15,.35,.50),.3,coat=.6),n=20); [lathe([(0,.05),(.06,0),(0,-.05)],(x+.09*np.cos(a),y+.05*np.sin(a),1.2+.04*np.sin(3*a)),mat('fl',(.95,.55,.20),.6),n=10) for a in np.linspace(0,2*np.pi,6)[:-1]]
def room_parlour(S,out):
    reset(S,(1152,768)); m=tm(); x0,x1=X(.8),X(23.2); yb=Y(5.6); yf=Y(14.6); floorw(m,(.42,.21,.09),yb,yf,x0,x1); H=walls(m,mat('wp',(.16,.34,.32),.8,noise=(1.5,(.12,.27,.26))),yb,yf,x0,x1)
    # the switchboard: the whole of the middle of the wall
    box((0,yb-.25,2.3),(7.6,.5,3.6),m['wood'],bev=.10); box((0,yb-.62,1.05),(7.8,.7,.16),m['wood2'],bev=.05); box((0,yb-.52,2.65),(7.0,.06,2.5),m['dark'],bev=.03); r=np.random.default_rng(3); L=[mat('l%d'%i,c,.3,emit=2.0,emitcol=c) for i,c in enumerate(((1,.62,.22),(.35,1,.65),(1,.35,.25)))]
    for i in range(24):
        for j in range(8): lathe([(0,.07),(.055,.04),(.065,0),(0,-.05)],(-3.3+i*.287,yb-.57,1.65+j*.29),m['brass'] if r.random()<.80 else L[r.integers(0,3)],n=10)
    for i in range(9): a,b=r.uniform(-3.2,3.2,2); z0,z1=1.65+.29*r.integers(0,8),1.65+.29*r.integers(0,8); c=((.60,.09,.07),(.80,.55,.12),(.12,.38,.46))[i%3]; tube([(a+(b-a)*t,yb-.65-.22*np.sin(np.pi*t),z0+(z1-z0)*t-.9*np.sin(np.pi*t)*(.4+.1*(i%4))) for t in np.linspace(0,1,26)],.032,mat('cd%d'%i,c,.5))
    # counter of pies, left; record player, right
    box((X(4.2),Y(8.1,.8),.5),(4.6,.9,1.0),m['wood2'],bev=.08); box((X(4.2),Y(8.1,.8),1.04),(4.8,1.05,.09),m['cream'],bev=.03)
    for i in range(4): cx=X(2.8+i*.95); y=Y(8.1,.8); lathe([(0,.14),(.26,.12),(.34,.08),(.30,0),(0,0)],(cx,y,1.09),mat('pi%d'%i,((.66,.36,.12),(.55,.12,.16),(.72,.50,.20),(.60,.30,.10))[i],.6,bump=(20,.5)),n=30)
    for i in range(3): box((X(2.7+i*1.5),yb-.25,3.0),(1.1,.10,.8),m['wood'],bev=.04); box((X(2.7+i*1.5),yb-.32,3.0),(.94,.04,.64),mat('pic%d'%i,((.75,.60,.35),(.20,.35,.48),(.55,.25,.20))[i],.6,noise=(3,((.45,.30,.15),(.60,.55,.40),(.85,.65,.35))[i])),bev=.01)
    bx,by=X(20.6),Y(7.9,.8); box((bx,by,.5),(1.7,.9,1.0),m['wood'],bev=.08); lathe([(0,.05),(.42,.05),(.42,0),(0,0)],(bx-.1,by,1.02),m['dark'],n=40); lathe([(0,.09),(.14,.09),(.14,0)],(bx-.1,by,1.03),m['red'],n=24); hn=lathe([(.06,0),(.10,.35),(.24,.75),(.62,1.05),(.66,1.05)],(0,0,0),m['brass'],n=44); hn.location=(bx+.45,by+.2,1.1); hn.rotation_euler=(.55,-.35,0)
    for i in range(3): box((X(18.2+i*2.0),yb-.25,3.2),(1.3,.10,1.7),m['wood2'],bev=.04) if i<2 else None; 
    for i in range(2): box((X(18.2+i*2.0),yb-.32,3.2),(1.1,.05,1.5),mat('win',(1,.72,.34),.3,emit=.9,emitcol=(1,.58,.22)),bev=.02); box((X(18.2+i*2.0),yb-.36,3.2),(.05,.03,1.5),m['wood2'],bev=0); box((X(18.2+i*2.0),yb-.36,3.2),(1.1,.03,.05),m['wood2'],bev=0)
    cl=mat('cl',(.90,.82,.66),.85,bump=(30,.3)); table(X(4.6),11.8,m,cl); table(X(19.4),11.8,m,cl)
    for i,c in enumerate(((.10,.28,.30),(.80,.62,.36),(.45,.10,.08))): lathe([(0,.02+.006*i),(2.5-.5*i,.02+.006*i),(2.51-.5*i,0)],(0,Y(11.0),0),mat('rg%d'%i,c,.95,bump=(40,.8)),n=72)
    for x in(8.0,16.0): lathe([(0,.3),(.22,.22),(.28,0),(.2,-.2),(0,-.26)],(X(x),yb-.55,4.75),mat('lm',(1,.8,.5),.3,emit=2,emitcol=(1,.62,.28)),n=24); point((X(x),yb-1.5,4.2),170,(1,.72,.42),.4)
    p,al=finish(S,out,1.05,.55); B=np.array((12,10,20.)); Image.fromarray(np.clip(p*al+B*(1-al),0,255).astype(np.uint8)).save(out)
def cog(x,y,z,r,n,m,th=.18):
    pts=[]; 
    for i in range(n*4): a=2*np.pi*i/(n*4); q=r if i%4 in(0,1) else r*.86; pts.append((q*np.cos(a),q*np.sin(a)))
    N=len(pts); v=[(x+p[0],y,z+p[1]) for p in pts]+[(x+p[0],y-th,z+p[1]) for p in pts]; f=[list(range(N,2*N))]+[[i,(i+1)%N,N+(i+1)%N,N+i] for i in range(N)]; mesh('cog',v,f,m,smooth=False)
    o=lathe([(0,.06),(r*.55,.05),(r*.58,0)],(0,0,0),mat('cgd',(.04,.035,.04),.6),n=36); o.rotation_euler=(math.radians(90),0,0); o.location=(x,y-th,z); o=lathe([(0,.16),(r*.18,.14),(r*.20,0)],(0,0,0),m,n=30); o.rotation_euler=(math.radians(90),0,0); o.location=(x,y-th,z); [tube([(x,y-th-.05,z),(x+r*.8*np.cos(a),y-th-.05,z+r*.8*np.sin(a))],r*.07,m) for a in np.linspace(0,2*np.pi,6)[:-1]]
def room_works(S,out):
    reset(S,(1152,768)); m=tm(); x0,x1=X(.8),X(23.2); yb=Y(5.6); yf=Y(14.6); floorw(m,(.30,.17,.10),yb,yf,x0,x1,5); H=walls(m,mat('wr',(.40,.15,.10),.8,noise=(2,(.30,.10,.07))),yb,yf,x0,x1); C=mat('cf',(.92,.86,.68),.4,emit=.45,emitcol=(1,.88,.62))
    o=lathe([(0,0),(1.55,0)],(0,0,0),C,n=70); o.rotation_euler=(math.radians(90),0,0); o.location=(0,yb-.28,2.9); tube([(1.6*np.cos(a),yb-.28,2.9+1.6*np.sin(a)) for a in np.linspace(0,2*np.pi,70)],.12,m['brass'])
    for h in range(12): a=h*np.pi/6; tube([(1.2*np.sin(a),yb-.33,2.9+1.2*np.cos(a)),(1.42*np.sin(a),yb-.33,2.9+1.42*np.cos(a))],.04,m['dark'])
    tube([(0,yb-.36,2.9),(0,yb-.36,1.9)],.06,m['dark']); tube([(0,yb-.38,2.9),(0,yb-.38,4.15)],.04,m['dark'])
    for x,z,r,n,mm in((-3.4,3.3,1.15,16,'brass'),(-5.0,2.3,.85,12,'iron'),(-2.45,1.75,.62,10,'iron'),(3.3,2.2,1.0,14,'iron'),(4.75,3.3,.95,13,'brass'),(2.6,3.75,.55,9,'brass')): cog(x,yb-.12,z,r,n,m[mm])
    # the bell
    bx,by=X(20.2),Y(10.2); [tube([(bx+s*1.2,by,0),(bx+s*.95,by,3.4)],.13,m['wood']) for s in(-1,1)]; tube([(bx-1.15,by,3.35),(bx+1.15,by,3.35)],.13,m['wood']); lathe([(0,1.65),(.25,1.62),(.55,1.35),(.68,.8),(.78,.35),(1.0,.05),(1.03,0),(.95,0),(.7,.35),(0,.5)],(bx,by,1.6),m['brass'],n=64); lathe([(0,.18),(.16,.1),(.18,0),(.16,-.1),(0,-.18)],(bx,by-.05,1.52),m['iron'],n=24); tube([(bx,by-.1,1.5),(bx-.1,by-.35,.9),(bx-.05,by-.4,.45)],.04,m['cream'])
    # the winch that walks the sun along its rail
    wx,wy=X(4.0),Y(10.0); box((wx,wy,.45),(2.6,1.2,.9),m['wood2'],bev=.08); o=lathe([(0,.7),(.5,.7),(.5,.6),(.36,.58),(.36,-.58),(.5,-.6),(.5,-.7),(0,-.7)],(0,0,0),m['iron'],n=40); o.rotation_euler=(0,math.radians(90),0); o.location=(wx,wy,1.3); [tube([(wx-.5+i*.11,wy+.38*np.cos(a),1.3+.38*np.sin(a)) for a in np.linspace(0,2*np.pi,20)],.05,m['cream']) for i in range(10)]
    tube([(wx+1.15*1+.0,wy-.55*np.cos(a),1.3+.75*np.sin(a)) for a in np.linspace(0,2*np.pi,40)],.05,m['red']); tube([(wx+.7,wy,1.3),(wx+1.2,wy,1.3)],.08,m['iron']); tube([(wx,wy+.3,1.5),(wx-.4,yb-.3,4.0),(wx-.4,yb-.3,5.5)],.03,m['cream'])
    # wall of tally cards beside a bench
    box((X(12),Y(13.4)*0+Y(8.6,.0)*0+yb-.2,.0),(.1,.1,.1),m['dark']) if 0 else None
    box((X(8.0),Y(12.9),.75),(2.8,1.0,.12),m['wood'],bev=.03); [box((X(8.0)+sx*1.25,Y(12.9)+sy*.38,.35),(.12,.12,.7),m['wood2'],bev=.02) for sx in(-1,1) for sy in(-1,1)]; cog(X(7.4),Y(12.9),1.15,.32,9,m['brass'],.1); lathe([(0,0),(.16,0),(.18,.3),(.16,.32),(0,.3)],(X(8.7),Y(12.9),.82),m['red'],n=20)
    for i in range(6):
        for j in range(3): box((X(15.6)+i*.30,Y(13.2)+.35,.55+j*.36),(.24,.05,.28),m['cream'],bev=.01)
    box((X(15.6)+.75,Y(13.2)+.42,.75),(2.1,.10,1.5),m['wood'],bev=.04)
    for x in(8.4,15.6): point((X(x),yb-1.4,4.2),190,(1,.72,.42),.4)
    p,al=finish(S,out,1.05,.55); B=np.array((12,10,20.)); Image.fromarray(np.clip(p*al+B*(1-al),0,255).astype(np.uint8)).save(out)
# scenes
def rock(m_,seed=4):
    f=F((-4.2,-4.2,-3.2),(4.2,4.2,.9),70); r=np.random.default_rng(seed); f.add(f.ell((0,0,-1.1),(3.1,3.1,1.25)),.1)
    for _ in range(16): a=r.uniform(0,2*np.pi); f.add(f.ell((2.0*np.cos(a),2.0*np.sin(a),-1.3-r.uniform(0,.9)),(r.uniform(.6,1.1),r.uniform(.6,1.1),r.uniform(.5,1.0))),.25)
    f.mesh('rock',m_)
def scene_town(S,out,dusk=False):
    W,H=1280,800; reset(S,(W,H),True); world((.12,.12,.26),.5); bpy.context.scene.view_settings.exposure=.45; m=tm(); rk=mat('rk',(.24,.17,.20),.9,noise=(1.6,(.13,.10,.15)),bump=(7,.9)); rock(rk)
    lathe([(0,.16),(2.55,.14),(2.75,.05),(2.8,-.05),(0,-.1)],(0,0,0),mat('gr',(.14,.32,.08),.95,noise=(3,(.08,.22,.05)),bump=(30,.6)),n=80); ring((0,0,.10),2.78,.07,m['brass']); r=np.random.default_rng(7); W_=mat('win',(1,.70,.30),.3,emit=3 if dusk else 1.3,emitcol=(1,.60,.22))
    for i in range(13):
        a=i/13*2*np.pi+.2; d=1.95+.25*(i%2); x,y=d*np.cos(a),d*np.sin(a); s=r.uniform(.8,1.15); c=((.74,.56,.36),(.48,.14,.09),(.20,.36,.36),(.80,.70,.52))[i%4]
        ang=a+np.pi/2; o=box((x,y,.16+.22*s),(.52*s,.40*s,.44*s),mat('h%d'%i,c,.7),rz=ang,bev=.03); v=[(-.32*s,-.26*s,0),(.32*s,-.26*s,0),(.32*s,.26*s,0),(-.32*s,.26*s,0),(-.32*s,0,.26*s),(.32*s,0,.26*s)]; q=mesh('rf',v,[[0,1,5,4],[2,3,4,5],[0,4,3],[1,2,5],[3,2,1,0]],mat('rr%d'%(i%2),(.40,.10,.07) if i%2 else (.14,.18,.23),.6),smooth=False); q.location=(x,y,.16+.44*s); q.rotation_euler=(0,0,ang)
        for sx in(-.13,.13):
            for sd in(-1,1): px,py=sx*s*np.cos(ang)-sd*.205*s*np.sin(ang),sx*s*np.sin(ang)+sd*.205*s*np.cos(ang); box((x+px,y+py,.16+.24*s),(.10*s,.02,.13*s),W_,rz=ang,bev=0)
    lathe([(0,.10),(.50,.10),(.52,0),(0,0)],(0,0,.14),m['cream'],n=8); lathe([(0,.95),(.06,.90),(.30,.72),(.60,.60),(.58,.56),(0,.6)],(0,0,.14),mat('ro',(.10,.30,.32),.4,coat=.4),n=8); [tube([(.46*np.cos(a),.46*np.sin(a),.2),(.46*np.cos(a),.46*np.sin(a),.74)],.022,m['cream']) for a in np.linspace(0,2*np.pi,9)[:-1]]
    for i in range(16): a=r.uniform(0,2*np.pi); d=r.uniform(.8,2.6); x,y=d*np.cos(a),d*np.sin(a); lathe([(0,.24),(.10,.16),(.13,.05),(.05,-.05),(0,-.05)],(x,y,.30),mat('t%d'%(i%3),((.14,.32,.10),(.45,.22,.06),(.40,.10,.06))[i%3],.6),n=9)
    dg=glass('dome',(.93,.97,1),(.75,.85,1),.18); [setattr(n.inputs[3],'default_value',0) for n in dg.node_tree.nodes if n.type=='MAP_RANGE']; [setattr(l,'visible_glossy',False) for l in bpy.data.objects if l.type=='LIGHT']
    lathe([(3.0*np.sin(a),3.0*np.cos(a)*.86) for a in np.linspace(.001,1.55,40)],(0,0,.05),dg,n=96)
    P=[(2.7*np.cos(a),.3,.1+2.25*np.sin(a)) for a in np.linspace(.05,np.pi-.05,50)]; tube(P,.025,m['iron']); a=math.radians(12 if dusk else 48); p=(2.7*np.cos(a),.3,.1+2.25*np.sin(a)); e=.8 if dusk else 6; lathe([(.22*np.sin(t),.22*np.cos(t)) for t in np.linspace(.001,np.pi-.001,24)],p,mat('sun',(1,.68,.26),.4,emit=e,emitcol=(1,.60,.22)),n=30); point((p[0]*.9,.1,p[2]*.95),60 if dusk else 330,(1,.66,.32),.25)
    if dusk: point((0,-.3,.65),60,(1,.6,.28),.2)
    [setattr(l,'visible_glossy',False) for l in bpy.data.objects if l.type=='LIGHT']
    area((-8,-7,8),(0,0,0),4,700 if dusk else 1500,(1,.80,.62) if not dusk else (.62,.60,1)); area((8,6,2),(0,0,-1),4,1300,(.55,.50,1)); [setattr(l,'visible_glossy',False) for l in bpy.data.objects if l.type=='LIGHT']; cam((0,-12.5,5.2),(0,0,-.10),50); render('/tmp/work/_t%d.png'%dusk)
    bg=stars_bg(W,H,53,[(10,12,40),(30,30,86),(92,58,132),(226,140,116)]); comp('/tmp/work/_t%d.png'%dusk,bg,out,.5)
def scene_dusk(S,out): scene_town(S,out,True)
def scene_band(S,out):
    """the bandstand of an evening, with everybody on it"""
    W,H=1280,800; reset(S,(W,H),True); world((.16,.14,.30),.6); bpy.context.scene.view_settings.exposure=.5; m=tm(); sp=0
    def put(who,x,y,sc,rz):
        pre=set(bpy.context.collection.objects); (towner if who in('doris','monday','nineteen') else robot)(who,0); root=bpy.data.objects.new(who,None); bpy.context.collection.objects.link(root)
        for o in list(bpy.context.collection.objects):
            if o not in pre and o is not root: o.parent=root
        root.scale=(sc,)*3; root.location=(x,y,2.95*sc+.45); root.rotation_euler=(0,0,rz)
    lathe([(0,.45),(4.6,.45),(4.7,.35),(4.7,0),(0,0)],(0,0,0),m['wood2'],n=8); 
    put('mag',-2.4,.9,.92,.25); put('gerald',-.95,.2,.74,.12); put('monday',.55,.75,.82,-.05); put('lunch',2.0,.15,.74,-.2); put('doris',3.35,.7,.74,-.35)
    # brass, mostly
    hn=lathe([(.05,0),(.07,.5),(.16,.85),(.46,1.15),(.50,1.15)],(0,0,0),m['brass'],n=40); hn.location=(-2.1,-.55,1.75); hn.rotation_euler=(1.0,.55,0); hn=lathe([(.03,0),(.04,.45),(.10,.62),(.24,.75)],(0,0,0),m['brass'],n=36); hn.location=(-.7,-.35,1.75); hn.rotation_euler=(1.35,.2,0)
    o=lathe([(0,.22),(.62,.22),(.64,.18),(.64,-.18),(.62,-.22),(0,-.22)],(0,0,0),m['cream'],n=50); o.rotation_euler=(math.radians(90),0,.1); o.location=(2.0,-.75,1.15); ring((0,0,0),.65,.05,m['red']); h=bpy.context.collection.objects[-1]; h.rotation_euler=(math.radians(90),0,.1); h.location=(2.0,-.98,1.15)
    for a in np.linspace(0,2*np.pi,9)[:-1]+np.pi/8: 
        p=(4.4*np.cos(a),4.4*np.sin(a)); 
        if p[1]>-2.5 or abs(p[0])>3: tube([(p[0],p[1],.4),(p[0],p[1],5.0)],.11,m['cream'])
    bl=mat('bulb',(1,.72,.32),.3,emit=5,emitcol=(1,.60,.24))
    for q in range(3):
        for t in np.linspace(0,1,17): x=-4.6+9.2*t; z=4.55-.65*np.sin(np.pi*((t*2)%1))-.05*q; q==0 and lathe([(0,.10),(.08,.05),(.10,0),(.07,-.08),(0,-.11)],(x,-1.6,z),bl,n=14)
    tube([(-4.6+9.2*t,-1.6,4.68-.65*abs(np.sin(np.pi*t*2))) for t in np.linspace(0,1,80)],.02,m['dark'])
    for x in(-3,0,3): point((x,-2.4,3.8),150,(1,.68,.34),.3)
    area((0,-9,2),(0,0,1.6),4,520,(1,.78,.56)); area((-6,4,6),(0,0,1.5),3,700,(.60,.55,1)); cam((0,-13.0,2.7),(0,0,2.25),50); render('/tmp/work/_b.png')
    bg=stars_bg(W,H,66,[(14,14,48),(34,34,96),(100,60,130),(224,130,110)]); comp('/tmp/work/_b.png',bg,out,.6)
if __name__=='__main__':
    a=sys.argv
    if a[1]=='p' and a[2]=='monday': _c=crew.cam; crew.cam=lambda *q: _c((1.7,-6.9,.25),(0,0,-.30),84); crew.portrait(a[2],a[3],int(a[4]),int(a[5]))
    elif a[1]=='p': crew.portrait(a[2],a[3],int(a[4]),int(a[5]))
    elif a[1]=='s': crew.sheet(a[2],a[3],int(a[4]))
    else: globals()[a[1]](int(a[2]),a[3])
