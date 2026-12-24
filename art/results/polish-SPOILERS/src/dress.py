"""Second pass over the eight plainest rooms: the same rooms, furnished and lit.
python dress.py <room> <samples> out.png"""
import sys; sys.path.insert(0,'/tmp/work/art3d')
import rooms, reach, town
from town import *
W=lambda n: sys.argv[1]==n
def bulbmat(c=(1,.70,.34),e=5): return mat('blb',c,.3,emit=e,emitcol=c)
def inlay(mt,yb,yf,x1,off=.62,r=1.9,w=.028,top=True):
    """a thin line let into the floor all round, with a quarter turn in the front corners"""
    z=.006; a,b=x1-off,yf+off; t=yb-off-.25
    def flat(p,q,ww=w): L=math.hypot(q[0]-p[0],q[1]-p[1]); box(((p[0]+q[0])/2,(p[1]+q[1])/2,z),(L,ww*2,.012),mt,rz=math.atan2(q[1]-p[1],q[0]-p[0]),bev=0)
    for d in(0,.17):
        for s in(-1,1):
            flat((s*(a-d),b+d),(s*(a-d),t-d)); flat((s*(a-d),b+d),(s*1.25,b+d))
        if top: flat((-a+d,t-d),(a-d,t-d))
    for s in(-1,1):
        for q in(r,r-.2): 
            P=[(s*(a-.17-q*np.cos(g)),b+.17+q*np.sin(g)) for g in np.linspace(0,np.pi/2,18)]
            [flat(P[i],P[i+1]) for i in range(17)]
def wainscot(mt,cap,yb,x1,h=1.15,gap=1.45,step=.62):
    x=-x1+.12
    while x<x1-.1:
        if abs(x+step/2)>gap: box((x+step/2,yb-.02,h/2+.1),(step-.05,.12,h),mt,bev=.03)
        x+=step
    for s in(-1,1): L=x1-gap; box((s*(gap+L/2),yb-.08,h+.13),(L,.16,.09),cap,bev=.02)
def garland(yb,z,xs,cols,bulb,cord,sag=.42,n=9,y=-.80):
    for a,b in zip(xs[:-1],xs[1:]):
        P=[(a+(b-a)*t,yb+y,z-sag*math.sin(np.pi*t)) for t in np.linspace(0,1,24)]; tube(P,.018,cord)
        for i in range(n):
            t=(i+.5)/n; p=(a+(b-a)*t,yb+y-.02,z-sag*math.sin(np.pi*t)-.09)
            lathe([(0,.10),(.06,.05),(.085,-.02),(.05,-.10),(0,-.12)],p,bulb if i%3==1 else cols[i%len(cols)],n=12)
def leaves(c,s,mt,n=34,droop=1.,seed=1,L0=1.):
    r=np.random.default_rng(seed); V=[];Fc=[]
    for i in range(n):
        a=r.uniform(0,2*np.pi); L=L0*s*r.uniform(.6,1.1); w=.085*s*r.uniform(.8,1.3); el=r.uniform(.5,1.35); d=np.array((np.cos(a),np.sin(a)*.8)); k=len(V); pr=np.array((-d[1],d[0]))
        for j,t in enumerate(np.linspace(0,1,7)):
            rr=L*t*np.cos(el*(1-.4*t)); z=L*(t*np.sin(el)-droop*.95*t*t); ww=w*np.sin(np.pi*min(.97,t*.9+.08))
            for q in(-1,0,1): V.append((c[0]+d[0]*rr+pr[0]*q*ww,c[1]+d[1]*rr+pr[1]*q*ww,c[2]+z+(.03*s if q else 0)))
        for j in range(6):
            for q in(0,1): e=k+j*3+q; Fc.append([e,e+1,e+4,e+3])
    o=mesh('lv',V,Fc,mt); return o
def leafmats(): return [mat('lf%d'%i,c,.5,coat=.25,noise=(4,tuple(np.array(c)*.5))) for i,c in enumerate(((.10,.30,.08),(.16,.36,.10),(.06,.24,.12)))]
def hangplant(x,z,yb,m,s=1.,seed=1,flower=None):
    y=yb-1.0; pot=mat('pt',(.42,.18,.09),.6,bump=(20,.3)); lathe([(0,-.28),(.16,-.26),(.30,.02),(.33,.05),(.29,.06),(0,.02)],(x,y,z),pot,n=28)
    for q in(-1,1): tube([(x+q*.30,y,z+.04),(x,y,z+1.5)],.013,m['brass'])
    LM=leafmats(); leaves((x,y,z+.05),.85,LM[seed%3],36,1.0,seed); r=np.random.default_rng(seed)
    for i in range(7): # trailing stems
        a=r.uniform(-1,1); L=r.uniform(.5,1.35); P=[(x+a*.32+.10*np.sin(t*5+i),y-.22,z+.05-L*t) for t in np.linspace(0,1,8)]; tube(P,.014,LM[0])
        for p in P[1:]: 
            for q in(-1,1): lathe([(0,.02),(.065,0),(0,-.02)],(p[0]+q*.06,p[1]-.02,p[2]),LM[(i+1)%3],n=8)
        if flower: lathe([(0,.05),(.07,.0),(0,-.05)],P[-1],flower,n=10)
def potplant(x,y,s,m,seed=1,col=(.42,.18,.09)):
    print('RECT',name,round(x+12,2),round(8-y*SN,2),s,flush=True)
    lathe([(0,0),(.26,0),(.36,.5),(.40,.52),(.34,.54),(0,.48)],(x,y,0),mat('pp',col,.5,coat=.4,bump=(14,.2)),scale=s,n=32); ring((x,y,.50*s),.39*s,.03*s,m['brass']); LM=leafmats(); leaves((x,y,.48*s),1.05*s,LM[seed%3],46,.75,seed,1.15); leaves((x,y,.5*s),.7*s,LM[(seed+1)%3],20,.4,seed+9)
def sconce(x,yb,z,m,power=90,col=(1,.66,.34),y=-.42):
    lathe([(0,.05),(.13,.03),(.15,0)],(x,yb+y+.14,z),m['brass'],n=20); tube([(x,yb+y+.15,z),(x,yb+y-.08,z-.12),(x,yb+y-.12,z+.08)],.028,m['brass']); lathe([(0,.38),(.05,.34),(.13,.20),(.15,.06),(.08,-.02),(0,-.03)],(x,yb+y-.12,z+.12),bulbmat(col,4),n=20); lathe([(.08,-.05),(.17,.05),(.18,.09)],(x,yb+y-.12,z+.10),m['brass'],n=20); point((x,yb+y-.75,z+.35),power,col,.25)
def pool(x,ty,power,col,r=.9,z=4.4): l=area((x,Y(ty)-.6,z),(x,Y(ty),0),r,power*.42,col); l.data.spread=math.radians(95); l.visible_camera=False; l.visible_glossy=False
def frame(x,z,w,h,yb,m,mt,y=-.16): box((x,yb+y,z),(w+.18,.09,h+.18),m['brass'],bev=.03); box((x,yb+y-.05,z),(w,.04,h),mt,bev=.01)
def rug(x,ty,w,d,cols,fr=True):
    y=Y(ty)
    for i,c in enumerate(cols): k=.16*i; box((x,y,.012+.006*i),(w-2*k*1.6,d-2*k*1.6,.02),mat('rgg%d'%i,c,.95,noise=(9,tuple(np.array(c)*.7)),bump=(40,.8)),bev=.0)
    if fr:
        t=mat('fri',(.62,.48,.30),.95)
        for s in(-1,1): [tube([(x+s*w/2,y+q,.02),(x+s*(w/2+.13),y+q+.01,.02)],.014,t) for q in np.linspace(-d/2+.05,d/2-.05,int(d/.09))]
def book(x,y,z,n,seed):
    r=np.random.default_rng(seed)
    for i in range(n): c=[(.35,.08,.07),(.08,.20,.24),(.50,.34,.12),(.16,.12,.26),(.12,.26,.14)][r.integers(0,5)]; w=r.uniform(.07,.13); h=r.uniform(.42,.62); box((x+w/2,y,z+h/2),(w-.008,.36,h),mat('bk%d'%i,c,.6),bev=.01); x+=w
    return x
def ladder_shelf(x,z,w,yb,m,seed=1,what='book'):
    box((x,yb-.32,z),(w,.42,.07),m['wood2'],bev=.02); [tube([(x+s*w*.4,yb-.1,z-.28),(x+s*w*.4,yb-.46,z-.03)],.03,m['brass']) for s in(-1,1)]
    if what=='book': book(x-w/2+.08,yb-.32,z+.04,int(w/.115)-2,seed)
    else:
        r=np.random.default_rng(seed)
        for q in np.linspace(-w/2+.22,w/2-.22,int(w/.42)): 
            c=[(.75,.30,.22),(.85,.62,.30),(.30,.55,.60),(.80,.72,.62)][r.integers(0,4)]; lathe([(0,0),(.12,0),(.17,.14),(.09,.28),(.07,.34),(.10,.38),(0,.36)],(x+q,yb-.32,z+.04),mat('vs%d'%r.integers(99),c,.35,coat=.6),n=22,scale=r.uniform(.8,1.15))
# ---- what each room gets
def went(m,name):
    yb,yf=Y(5.6),Y(14.6); H=(5.6-.75)/CS; x1=X(23.2); gold=mat('ig',(.62,.42,.18),.45,metal=.6); wa=mat('wnc',(.17,.085,.05),.5,noise=(2.4,(.10,.05,.03)),coat=.25,bump=(10,.2))
    wainscot(wa,m['wood2'],yb,x1); inlay(gold,yb,yf,x1,top=name!='tail')
    cols=[mat('gb%d'%i,c,.35,coat=.6) for i,c in enumerate(((.70,.22,.12),(.12,.34,.38),(.80,.55,.20),(.45,.16,.34)))]
    xs=np.linspace(-x1+.5,x1-.5,9); garland(yb,H-.55,xs,cols,mat('shl',(.74,.62,.48),.4,coat=.5),m['dark'],y=-1.0) # beads and shells: this ship shows no lamps
    if name=='lead':
        hangplant(X(16.75),4.6,yb,m,.8,5,cols[2])
        rug(X(4.6),9.4,3.6,1.7,((.12,.22,.26),(.58,.40,.22),(.26,.09,.10))); potplant(X(1.55),Y(9.6),.85,m,7); potplant(X(22.4),Y(9.2),1.0,m,4,(.14,.26,.30)); pool(0,11,420,(1,.72,.42)); pool(X(4.5),9.6,170,(1,.68,.38)); pool(X(19.6),11.5,200,(1,.66,.36))
    if name=='table':
        hangplant(X(16.5),4.5,yb,m,.9,2,cols[2]); ladder_shelf(X(16.4),1.7,1.3,yb,m,8,'pot'); potplant(X(1.6),Y(7.2),1.0,m,6,(.14,.26,.30)); potplant(X(1.6),Y(13.6),.95,m,3); potplant(X(22.4),Y(13.5),1.0,m,8); rug(0,10.45,17.6,5.2,((.20,.075,.09),(.46,.31,.18),(.10,.16,.20))); pool(X(8),10.4,330,(1,.72,.42)); pool(X(16),10.4,330,(1,.72,.42)); 
    if name=='tail':
        ladder_shelf(X(15.6),1.5,1.7,yb,m,3,'pot'); rug(X(17.4),12.0,3.4,1.7,((.10,.20,.22),(.50,.35,.20),(.30,.10,.10))) ; pool(X(12),12.6,260,(1,.72,.44)); pool(X(19),10,300,(1,.70,.40));
def hadal(m,name):
    yb,yf=Y(5.6),Y(14.6); H=(5.6-.75)/CS; x1=X(23.2); tl=mat('tl',(.60,.50,.34),.3,coat=.6,noise=(6,(.48,.38,.25))); tk=mat('tk',(.05,.30,.34),.25,coat=.7,noise=(5,(.03,.20,.25)))
    gap=1.95 if name!='heart' else 0
    # glazed tiles to waist height, two rows of them, and a wave in brass over the top
    x=-x1+.1; i=0
    while x<x1-.1:
        if abs(x+.24)>gap: [box((x+.24,yb-.03,.55+j*.48),(.45,.10,.45),tk if (i+j)%2 else tl,bev=.03) for j in range(2)]
        x+=.48; i+=1
    for s in(-1,1): a,b=max(gap,.02),x1-.05; tube([(s*(a+(b-a)*t),yb-.14,1.42+.07*np.sin((a+(b-a)*t)*5.2)) for t in np.linspace(0,1,150)],.035,m['brass'])
    inlay(mat('ig',(.66,.46,.20),.35,metal=.8),yb,yf,x1)
    def gauge(x,z,r=.34,a=.7):
        o=lathe([(0,0),(r,0)],(0,0,0),mat('gf',(.92,.86,.68),.4,emit=.35,emitcol=(1,.86,.6)),n=40); o.rotation_euler=(math.radians(90),0,0); o.location=(x,yb-.30,z); tube([(x+r*np.cos(q),yb-.32,z+r*np.sin(q)) for q in np.linspace(0,2*np.pi,40)],.055,m['brass']); tube([(x,yb-.34,z),(x+r*.75*np.cos(a),yb-.34,z+r*.75*np.sin(a))],.022,m['red']); tube([(x,yb-.2,z-r),(x,yb-.2,1.4)],.05,m['brass'])
        for q in np.linspace(-.6,np.pi+.6,9): tube([(x+r*.72*np.cos(q),yb-.33,z+r*.72*np.sin(q)),(x+r*.88*np.cos(q),yb-.33,z+r*.88*np.sin(q))],.012,m['dark'])
    def pipe(z,rr=.09): 
        for s in(-1,1): tube([(s*(gap+.35),yb-.62,z),(s*(x1-.3),yb-.62,z)],rr,m['brass']); [ring_x(s*q,yb-.62,z,rr*1.6,m) for q in np.arange(gap+.8,x1-.4,1.9)]
    def ring_x(x,y,z,r,m): tube([(x,y+r*np.cos(a),z+r*np.sin(a)) for a in np.linspace(0,2*np.pi,20)],.035,m['wood2'])
    pipe(5.15,.10); pipe(5.45,.06)
    if name=='lock':
        gauge(X(7.35),3.2); gauge(X(7.35)+.0,2.25,.26,2.2); gauge(X(16.65),3.0,.36,1.6); ladder_shelf(X(21.9),2.0,1.5,yb,m,3,'pot'); ladder_shelf(X(1.95),2.0,1.2,yb,m,5,'pot')
        potplant(X(22.4),Y(7.1),1.1,m,3,(.10,.30,.34)); potplant(X(22.3),Y(13.5),1.0,m,6,(.45,.13,.08)); rug(X(6.6),11.0,2.9,1.6,((.45,.10,.08),(.80,.62,.36),(.09,.24,.30)),False) if 0 else None
        pool(X(18.5),10.6,260,(1,.72,.42)); pool(X(4.5),9.2,240,(1,.82,.6)); pool(0,11.5,260,(1,.80,.58))
    if name=='round':
        gauge(X(7.6),3.0,.36,1.1); gauge(X(16.4),3.0,.36,2.4); coral(X(22.4),6.6,.75,(1,.45,.35),21); coral(X(1.6),6.6,.8,(.95,.75,.35),22); coral(X(3.2),13.7,.6,(.85,.4,.8),23); coral(X(20.8),13.8,.6,(.4,.9,.8),24); pool(0,10.4,420,(.75,.95,1)); 
        for x in(3.4,20.6): point((X(x),Y(8.0)-.8,1.9),40,(1,.75,.45),.3)
    if name=='heart':
        gauge(X(6.2),3.2,.42,1.0); gauge(X(17.8),3.2,.42,2.0); gauge(X(7.6),2.7,.28,.4); gauge(X(16.4),2.7,.28,2.6); coral(X(1.7),7.0,.9,(1,.62,.3),31); coral(X(22.3),7.0,.9,(.95,.4,.6),32); pool(0,9.5,360,(1,.82,.75)); point((0,Y(8.4)-1.6,2.6),120,(1,.45,.40),.5)
    if name!='lock': # weed that has got in, along the foot of the wall
        r=np.random.default_rng(5); wm=[mat('wd%d'%i,c,.5,coat=.3) for i,c in enumerate(((.05,.30,.16),(.12,.36,.12)))]
        for _ in range(46):
            x=r.choice((-1,1))*r.uniform(max(gap+.4,2.6),x1-.3); h=r.uniform(.35,1.15); p=r.uniform(0,6); tube([(x+.10*np.sin(t*4+p)*t,yb-.42-.1*r.random(),h*t) for t in np.linspace(0,1,8)],.032,wm[r.integers(0,2)])
def weekend(m,name):
    yb,yf=Y(5.6),Y(14.6); H=(5.6-.75)/CS; x1=X(23.2); inlay(mat('ig',(.66,.44,.18),.4,metal=.7),yb,yf,x1)
    if name=='parlour':
        # paper on the walls: stripes, and a small flower between them
        st=mat('sp',(.24,.45,.41),.85); fl=mat('pf',(.80,.66,.42),.8)
        for i,x in enumerate(np.arange(-x1+.5,x1-.2,.9)):
            box((x,yb+.015,3.6),(.16,.05,4.4),st,bev=0)
            for j in range(7 if x+.45<x1-.1 else 0): z=1.7+j*.62+(i%2)*.31; [lathe([(0,.012),(.045,0)],(0,0,0),fl,n=8) for _ in(0,)]; o=bpy.context.collection.objects[-1]; o.rotation_euler=(math.radians(90),0,0); o.location=(x+.45,yb+.01,z)
        cols=[mat('pn%d'%i,c,.8) for i,c in enumerate(((.62,.10,.08),(.90,.80,.60),(.12,.34,.38),(.85,.58,.18)))]; bunt(yb,H-.42,np.linspace(-x1+.4,x1-.4,8),cols,m)
        cur=mat('cu',(.55,.12,.09),.85,sheen=.4)
        for x in(X(18.2),X(20.2)):
            for s in(-1,1): curtain(x+s*.62,yb-.45,4.35,1.95,.42,cur)
            tube([(x-.95,yb-.45,4.38),(x+.95,yb-.45,4.38)],.035,m['brass'])
        potplant(X(1.6),Y(6.6),1.05,m,2,(.14,.32,.34)); potplant(X(22.4),Y(6.6),1.0,m,5); potplant(X(1.6),Y(13.7),1.0,m,7); potplant(X(22.4),Y(13.6),1.0,m,9,(.14,.32,.34)); hangplant(X(7.0),4.6,yb,m,.9,4,cols[3]) if 0 else None
        box((X(22.3),yb-.33,2.6),(1.0,.5,.08),m['wood2']); book(X(21.9),yb-.33,2.66,7,3)
        pool(0,11,380,(1,.76,.48)); pool(X(4.6),11.8,220,(1,.72,.42)); pool(X(19.4),11.8,220,(1,.72,.42))
    else:
        cols=[mat('pn%d'%i,c,.8) for i,c in enumerate(((.12,.34,.38),(.90,.80,.60),(.85,.58,.18)))]; bunt(yb,H-.42,np.linspace(-x1+.4,x1-.4,8),cols,m)
        bd=mat('bd',(.24,.12,.06),.6); 
        for bx in(X(2.6),X(21.6)):
            box((bx,yb-.10,3.1),(2.7,.08,2.2),bd,bev=.03); r=np.random.default_rng(int(bx+30))
            for i in range(6): # tools on hooks
                x=bx-1.1+i*.44; h=r.uniform(.7,1.4); k=i%3; tube([(x,yb-.24,4.0),(x,yb-.24,4.0-h)],.045,m['wood'] if k else m['iron'])
                if k==0: ring_z(x,yb-.24,4.0-h-.12,.12,m['iron'])
                elif k==1: box((x,yb-.26,4.0-h),(.36,.12,.18),m['iron'],bev=.03)
                else: box((x,yb-.24,4.0-h-.12),(.13,.05,.36),m['brass'],bev=.02)
        potplant(X(22.4),Y(13.6),1.0,m,9,(.14,.32,.34)); potplant(X(1.6),Y(13.6),1.0,m,4)
        for i,c in enumerate(((.42,.12,.08),(.80,.62,.36),(.10,.28,.30))): lathe([(0,.02+.006*i),(2.3-.5*i,.02+.006*i),(2.31-.5*i,0)],(0,Y(10.8),0),mat('rg%d'%i,c,.95,bump=(40,.8)),n=72)
        for x,ty,h,rr in((X(1.75),7.0,1.1,.5),(X(2.9),6.7,.8,.42),(X(22.3),6.9,1.1,.5)): lathe([(0,0),(rr*.85,0),(rr,h*.5),(rr*.85,h),(0,h)],(x,Y(ty),0),m['wood'],n=30); [ring((x,Y(ty),h*q),rr*(.93 if q!=.5 else 1.01),.03,m['iron']) for q in(.18,.82)]
        pool(0,10.8,420,(1,.76,.48)); pool(X(4),10.6,220,(1,.72,.42)); pool(X(20.2),10.6,260,(1,.72,.42)); pool(X(8),13,140,(1,.72,.42)); pool(X(16.4),13,140,(1,.72,.42))
def ring_z(x,y,z,r,mt): tube([(x+r*np.cos(a),y,z+r*np.sin(a)) for a in np.linspace(0,2*np.pi,20)],.04,mt)
def curtain(x,y,z1,z0,w,mt):
    nu,nv=40,16; U,V=np.meshgrid(np.linspace(0,1,nu),np.linspace(0,1,nv)); P=np.stack([x-w/2+U*w,y-.06*np.sin(U*22),z1-(z1-z0)*V],-1).reshape(-1,3); mesh('cur',P,[(j*nu+i,j*nu+i+1,(j+1)*nu+i+1,(j+1)*nu+i) for j in range(nv-1) for i in range(nu-1)],mt)
def bunt(yb,z,xs,cols,m,y=-.62,sag=.34,n=7):
    k=0
    for a,b in zip(xs[:-1],xs[1:]):
        f=lambda t:(a+(b-a)*t,yb+y,z-sag*math.sin(np.pi*t)); tube([f(t) for t in np.linspace(0,1,20)],.016,m['cream'])
        for i in range(n): p=f((i+.14)/n); q=f((i+.86)/n); mesh('fl',[p,q,((p[0]+q[0])/2,p[1]-.04,(p[2]+q[2])/2-.46)],[[0,1,2]],cols[k%len(cols)],smooth=False); k+=1
MT={}
def keep(f,key):
    def g(*a,**k): r=f(*a,**k); MT[key]=r[0] if isinstance(r,tuple) else r; return r
    return g
rooms.common=keep(rooms.common,'m'); reach.start=keep(reach.start,'m'); town.tm=keep(town.tm,'m'); globals()['tm']=town.tm
_c,_f,_t=rooms.cam_room,reach.fin,town.finish
name=sys.argv[1]
def cam2(S,out,W=1152): went(MT['m'],name); _c(S,out,W)
def fin2(S,out,tint=None,seed=1): hadal(MT['m'],name); _f(S,out,tint,seed)
def finish2(S,out,warm=1.,exp=.75): weekend(MT['m'],name); return _t(S,out,warm*.85,exp)
rooms.cam_room=cam2; reach.fin=fin2; town.finish=finish2
if __name__=='__main__':
    mod={'lead':rooms,'table':rooms,'tail':rooms,'lock':reach,'round':reach,'heart':reach,'parlour':town,'works':town}[name]
    getattr(mod,'room_'+name)(int(sys.argv[2]),sys.argv[3])
