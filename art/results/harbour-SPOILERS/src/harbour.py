import sys; sys.path.insert(0,'/tmp/work/art3d')
from listeners import *
CO=[(.10,.24,.17),(.44,.07,.05),(.62,.40,.08),(.12,.20,.42),(.36,.12,.30),(.55,.50,.42)]
def hm():
    m=tm(); m['stone']=mat('st',(.26,.25,.32),.85,noise=(2.4,(.17,.16,.23)),bump=(9,.5)); m['step']=mat('sp',(.46,.44,.48),.8,noise=(3,(.34,.32,.38)),bump=(14,.4)); m['gravel']=mat('gv',(.52,.46,.40),.95,noise=(16,(.26,.22,.20)),bump=(46,1.)); m['tin']=mat('tn',(.60,.62,.66),.28,metal=1,noise=(4,(.40,.42,.46)),bump=(3,.6)); return m
def door(x,y,m,c,num,sc=1.,back=False,arch=True,openly=0.,frame=None):
    """a front door, with its frame, its step, and nothing behind it"""
    D=mat('dr%d%.1f'%(num,x),c,.32,coat=.6,noise=(5,tuple(A(c)*.7)),bump=(30,.08)); f=frame or m['cream']; w,h=1.25*sc,2.55*sc
    box((x,y-.55*sc,.10),(w+.7*sc,1.1*sc,.2),m['step'],bev=.04); box((x,y-.25*sc,.26),(w+.4*sc,.6*sc,.14),m['step'],bev=.03); z=.32
    for s in(-1,1): box((x+s*(w/2+.12*sc),y,z+h/2),(.24*sc,.34*sc,h),f,bev=.04)
    box((x,y,z+h+.13*sc),(w+.62*sc,.40*sc,.26*sc),f,bev=.04); box((x,y-.1,z+h+.31*sc),(w+.8*sc,.62*sc,.10*sc),f,bev=.03)
    if arch: o=lathe([(0,0),(w*.42,0)],(0,0,0),mat('fan',(1,.55,.18),.3,emit=.55,emitcol=(1,.50,.14)),n=40); o.rotation_euler=(math.radians(90),0,0); o.location=(x,y-.20*sc,z+h-.36*sc); o.scale=(1,.62,1)
    pre=set(bpy.context.collection.objects)
    H=h-(.62*sc if arch else 0); box((x,y-.05*sc,z+H/2),(w-.04,.12*sc,H),D,bev=.02)
    for i in range(2):
        for s in(-1,1): box((x+s*w*.24,y-.13*sc,z+H*(.27+.42*i)),(w*.36,.05*sc,H*(.30 if i==0 else .34)),D,bev=.04)
    ring((0,0,0),.12*sc,.026*sc,m['brass']); k=bpy.context.collection.objects[-1]; k.rotation_euler=(math.radians(82),0,0); k.location=(x,y-.20*sc,z+H*.60); lathe([(0,.05*sc),(.05*sc,0),(0,-.05*sc)],(x,y-.20*sc,z+H*.60+.12*sc),m['brass'],n=16)
    lathe([(0,.055*sc),(.055*sc,0),(0,-.055*sc)],(x+w*.38,y-.20*sc,z+H*.46),m['brass'],n=16); box((x,y-.15*sc,z+H*.43),(.42*sc,.03*sc,.10*sc),m['brass'],bev=.02); box((x,y-.17*sc,z+H*.43),(.30*sc,.02*sc,.04*sc),m['dark'],bev=.0)
    if openly:
        r=bpy.data.objects.new('hinge',None); bpy.context.collection.objects.link(r); r.location=(x-w/2,y,0)
        for o in list(bpy.context.collection.objects):
            if o not in pre and o is not r: o.parent=r; o.matrix_parent_inverse=r.matrix_world.inverted(); o.location=(o.location[0]-(x-w/2),o.location[1]-y,o.location[2])
        r.rotation_euler=(0,0,openly)
def lamp(x,y,m,h=3.3,lit=True):
    lathe([(0,.5),(.09,.5),(.12,.38),(.20,.10),(.24,0),(0,0)],(x,y,0),m['iron'],n=20); tube([(x,y,.3),(x,y,h)],.055,m['iron']); box((x,y,h-.35),(.6,.05,.05),m['iron'],bev=.01)
    lathe([(0,.52),(.20,.46),(.23,.42),(.15,.04),(.12,0),(0,0)],(x,y,h),mat('lg',(1,.78,.42) if lit else (.35,.38,.45),.25,emit=2.6 if lit else 0,emitcol=(1,.62,.26),coat=.6),n=6); lathe([(0,.28),(.05,.22),(.10,.12),(.30,0),(0,0)],(x,y,h+.45),m['iron'],n=6)
    if lit: point((x,y-.35,h+.1),210,(1,.68,.34),.25)
def tray(x,y,w,d,m,fill,rz=0): box((x,y,.05),(w,d,.10),m['wood'],rz=rz,bev=.02); box((x,y,.11),(w-.16,d-.16,.08),fill,rz=rz,bev=.03); r=np.random.default_rng(int(abs(x*7+y))+3); c,s=math.cos(rz),math.sin(rz); [lathe([(0,.03),(.045,0),(0,-.03)],(x+a*c-b*s,y+a*s+b*c,.16),fill,n=7) for a,b in zip(r.uniform(-w/2+.15,w/2-.15,70),r.uniform(-d/2+.15,d/2-.15,70))]
def cobbles(m,x0,x1,yb,yf,seed=1):
    r=np.random.default_rng(seed); T=[mat('cb%d'%i,tuple(A((.20,.19,.27))*k),.55,coat=.35,bump=(16,.4)) for i,k in enumerate((.75,.95,1.15,1.4))]; box((0,(yb+yf)/2,-.16),(x1-x0,yb-yf,.3),m['dark'],bev=.05); y=yf+.22; j=0
    while y<yb:
        x=x0+.25+(j%2)*.24
        while x<x1-.1: box((x+r.normal(0,.015),y+r.normal(0,.015),.0),(.44,.40,.10),T[r.integers(0,4)],rz=r.normal(0,.04),bev=.09); x+=.48
        y+=.44; j+=1
def room_harbour_street(S,out):
    reset(S,(1152,768)); m=hm(); x0,x1=X(.8),X(23.2); yb=Y(5.6); yf=Y(14.6); cobbles(m,x0,x1,yb,yf)
    box((0,yb-.62,.05),(x1-x0,1.3,.14),m['step'],bev=.03)
    xs=[X(q) for q in(3.0,7.5,12,16.5,21)]
    for i,x in enumerate(xs): door(x,yb-.05,m,CO[i],5+2*i if i<2 else (9 if i==2 else 5+2*i),1.12 if i==2 else .98,frame=m['cream'] if i!=3 else m['wood2'])
    # the backs of them are held up with props, and nobody has ever seen fit to hide it
    for x in xs: tube([(x+.75,yb+.1,2.3),(x+1.25,yb+.9,.1)],.05,m['wood2'])
    for q in(5.25,9.7,14.3,18.75): lamp(X(q),yb-.75,m)
    tray(X(5.2),Y(9.3),2.6,1.3,m,m['gravel'],.02); tray(X(18.6),Y(9.0),2.4,1.2,m,m['gravel'],-.03)
    # a garden gate, with no garden
    gx,gy=X(3.2),Y(12.9); [box((gx+s*.95,gy,.75),(.20,.20,1.5),m['wood2'],bev=.03) for s in(-1,1)]; [lathe([(0,.16),(.12,.08),(.13,0),(0,-.03)],(gx+s*.95,gy,1.52),m['wood2'],n=14) for s in(-1,1)]; [box((gx-.66+i*.22,gy,.68),(.12,.05,1.0+.18*np.sin(np.pi*i/6)),m['cream'],bev=.02) for i in range(7)]; [box((gx,gy-.05,z),(1.6,.05,.10),m['cream'],bev=.01) for z in(.42,.92)]
    # a pillar box that has never had a letter in it, and a bench
    px,py=X(21.3),Y(12.6); lathe([(0,1.65),(.20,1.62),(.42,1.5),(.44,1.42),(.38,1.38),(.38,.18),(.43,.14),(.43,0),(0,0)],(px,py,0),mat('pb',(.12,.30,.46),.35,coat=.6),n=44); box((px,py-.37,1.18),(.40,.06,.07),m['dark'],bev=.01); bench(X(17.2),13.4,m); 
    r=np.random.default_rng(5); [lathe([(0,.20),(.24,.12),(.30,0),(.2,-.1),(0,-.1)],(x0+.4+r.uniform(0,.5),Y(6.8+i*1.1),.05),m['stone'],n=7) for i in range(7)]; [lathe([(0,.20),(.24,.12),(.30,0),(.2,-.1),(0,-.1)],(x1-.4-r.uniform(0,.5),Y(6.8+i*1.1),.05),m['stone'],n=7) for i in range(7)]
    for s in(-1,1): [box((s*q,yf-.02,.16),(.40,.22,.34),m['stone'],bev=.06) for q in np.arange(1.4,x1,.44)]
    p,al=finish(S,out,.55,.75); sk=stars_bg(1152,768,31,[(8,10,30),(14,18,54),(34,28,78),(52,40,92)]); q=p*al+sk*(1-al); Image.fromarray(np.clip(q,0,255).astype(np.uint8)).save(out)
def theset(x,y,m,s=1.):
    """the great receiver"""
    W=mat('ws',(.26,.095,.035),.32,coat=.7,noise=(3,(.15,.05,.018)),bump=(5,.25)); pts=[(-1.9,0),(-1.9,2.3)]+[(1.9*math.cos(a)*1.0,2.3+1.55*math.sin(a)) for a in np.linspace(np.pi,0,28)]+[(1.9,0)]; n=len(pts)
    v=[(x+p*s,y,z*s) for p,z in pts]+[(x+p*s,y+1.0*s,z*s) for p,z in pts]; mesh('set',v,[list(range(n))[::-1],list(range(n,2*n))]+[[i,(i+1)%n,n+(i+1)%n,n+i] for i in range(n)],W,smooth=False)
    tube([(x+p*s*.95,y-.02,max(z,.1)*s*.985) for p,z in pts],.07*s,m['brass']); G=mat('grl',(.52,.36,.17),.9,bump=(90,1.),noise=(30,(.36,.23,.10)))
    o=lathe([(0,.03),(1.12*s,.03),(1.12*s,0)],(0,0,0),G,n=60); o.rotation_euler=(math.radians(90),0,0); o.location=(x,y-.02,2.45*s); tube([(x+1.16*s*np.cos(a),y-.06,2.45*s+1.16*s*np.sin(a)) for a in np.linspace(0,2*np.pi,60)],.07*s,W)
    for i in range(-3,4): q=math.sqrt(max(0,1.1**2-(i*.30)**2)); tube([(x+i*.30*s,y-.09,(2.45-q)*s),(x+i*.30*s,y-.09,(2.45+q)*s)],.045*s,W)
    box((x,y-.05,.98*s),(2.2*s,.10,.46*s),mat('dial',(.9,.50,.14),.3,emit=.75,emitcol=(1,.48,.10)),bev=.03); [box((x+i*.18*s,y-.11,(.98+.06*(i%2))*s),(.018*s,.02,(.22 if i%3 else .32)*s),m['dark'],bev=0) for i in range(-5,6)]; box((x+.31*s,y-.12,.98*s),(.03*s,.02,.44*s),mat('ndl',(.7,.05,.03),.4),bev=0); tube([(x-1.1*s,y-.08,1.22*s),(x+1.1*s,y-.08,1.22*s)],.03,m['brass']); tube([(x-1.1*s,y-.08,.74*s),(x+1.1*s,y-.08,.74*s)],.03,m['brass'])
    for i in(-1,0,1): o=lathe([(0,.16),(.17,.15),(.20,.05),(.24,0),(0,0)],(0,0,0),m['brass'] if i else W,n=30); o.scale=(s,s,s); o.rotation_euler=(math.radians(90),0,0); o.location=(x+i*.75*s,y-.02,.40*s)
    point((x,y-1.1,1.1*s),110*s,(1,.66,.30),.3)
def cushion(x,y,c,i): lathe([(0,.20),(.30,.19),(.42,.10),(.43,.05),(.34,0),(0,0)],(x,y,0),mat('cu%d'%i,c,.9,sheen=.4,bump=(40,.4)),n=26); lathe([(0,.03),(.04,0),(0,-.02)],(x,y,.21),mat('cuq%d'%i,tuple(A(c)*.5),.8),n=10)
def room_harbour_set(S,out):
    reset(S,(1152,768)); m=hm(); x0,x1=X(.8),X(23.2); yb=Y(5.6); yf=Y(14.6); floorw(m,(.27,.14,.08),yb,yf,x0,x1,3); H=walls(m,mat('wb',(.075,.085,.22),.85,noise=(1.4,(.05,.055,.15)),bump=(14,.3)),yb,yf,x0,x1)
    for s in(-1,1): # curtains
        for i in range(9): xx=s*(2.75+i*.26); tube([(xx,yb-.30-.09*(i%2),H-.3),(xx+s*.03,yb-.34-.09*(i%2),2.4),(xx+s*.01,yb-.32-.09*(i%2),.08)],.15,mat('ct%d'%(i%2),(.36,.05,.07) if i%2 else (.28,.035,.05),.8,sheen=.5))
    theset(0,yb-1.15,m,1.18)
    # two aerials' worth of wire
    for i in range(5): tube([(-.3+i*.15,yb-.9,4.3),(-3.5-i*.9+i*2.2,yb-.35,4.2+.15*np.sin(i)),(-6+i*3.0,yb-.3,H)],.022,m['brass'])
    # shelves of what they wrote down: knotted string, since they'd no use for ink
    for s in(-1,1):
        bx=s*8.0; box((bx,yb-.35,1.8),(3.6,.6,3.5),m['wood2'],bev=.04); box((bx,yb-.62,1.8),(3.3,.12,3.2),m['dark'],bev=0); r=np.random.default_rng(8+s)
        for j in range(4):
            box((bx,yb-.62,.42+j*.78),(3.4,.5,.07),m['wood'],bev=.01)
            for i in range(9): c=[(.60,.46,.28),(.48,.12,.10),(.16,.30,.40),(.62,.58,.50),(.34,.38,.14)][r.integers(0,5)]; o=lathe([(0,.16),(.12,.15),(.17,.06),(.17,-.06),(.12,-.15),(0,-.16)],(0,0,0),mat('yn%d%d%d'%(s,j,i),c,.95,bump=(50,1.)),n=16); o.location=(bx-1.42+i*.355,yb-.74,.64+j*.78)
    CC=[(.40,.10,.09),(.12,.26,.30),(.46,.32,.10),(.24,.12,.28),(.16,.26,.12)]; k=0
    for j,ty in enumerate((9.4,11.0,12.6)):
        for q in(3.1,5.0,6.9,8.8,15.2,17.1,19.0,20.9): cushion(X(q+(j%2)*.5-.25),Y(ty),CC[(k*2+j)%5],k); k+=1
    for i,c in enumerate(((.10,.10,.26),(.52,.38,.18),(.34,.06,.07))): box((0,Y(11.2),.015+.006*i),(2.5-.35*i,6.4-.35*i,.02),mat('rn%d'%i,c,.95,bump=(40,.8)),bev=0)
    for x in(-9.6,9.6): lamp(x*.52,yb-.95,m,3.5)
    p,al=finish(S,out,.80,.60); B=A((12,10,20.)); Image.fromarray(np.clip(p*al+B*(1-al),0,255).astype(np.uint8)).save(out)
def room_harbour_nine(S,out):
    reset(S,(1152,768)); m=hm(); x0,x1=X(.8),X(23.2); yb=Y(5.6); yf=Y(14.6); r=np.random.default_rng(3)
    t1,t2=mat('tq1',(.62,.55,.42),.4,coat=.4,bump=(14,.15)),mat('tq2',(.30,.09,.06),.4,coat=.4,bump=(14,.15)); box((0,(yb+yf)/2,-.2),(x1-x0,yb-yf,.2),m['dark'],bev=0); n=22; w=(x1-x0)/n
    for i in range(n):
        for j in range(int((yb-yf)/w)+1): y=yf+(j+.5)*w; (y<yb) and box((x0+(i+.5)*w,y,-.05),(w-.02,w-.02,.1),t1 if (i+j)%2 else t2,bev=.012)
    H=walls(m,mat('wy',(.74,.56,.28),.8,noise=(1.6,(.64,.46,.21)),bump=(16,.15)),yb,yf,x0,x1)
    door(0,yb-.18,m,CO[2],9,1.22)
    # range and kettle
    G=mat('rg',(.09,.10,.12),.35,coat=.5,bump=(10,.2)); bx=X(5.6); box((bx,yb-.75,.62),(2.9,1.2,1.24),G,bev=.05); box((bx,yb-.75,1.28),(3.1,1.35,.10),m['iron'],bev=.02); box((bx,yb-.35,2.6),(1.0,.5,2.6),G,bev=.05); box((bx-.62,yb-1.37,.62),(1.0,.05,.7),m['iron'],bev=.03); box((bx+.62,yb-1.37,.62),(1.0,.05,.7),mat('fr',(1,.40,.10),.4,emit=2.2,emitcol=(1,.34,.08)),bev=.03); [tube([(bx+.2+i*.21,yb-1.42,.3),(bx+.2+i*.21,yb-1.42,.95)],.02,G) for i in range(5)]; point((bx+.6,yb-2.0,.6),60,(1,.45,.15),.2)
    C=mat('kt',(.62,.24,.10),.25,metal=.9,bump=(30,.1)); kx=bx+.55; lathe([(0,.62),(.08,.60),(.10,.54),(.30,.48),(.42,.30),(.42,.10),(.36,0),(0,0)],(kx,yb-.95,1.33),C,n=44); tube([(kx-.36,yb-.95,1.55),(kx-.58,yb-1.0,1.70),(kx-.66,yb-1.02,1.92)],.06,C); tube([(kx+.32*np.cos(a),yb-.95,1.78+.40*np.sin(a)) for a in np.linspace(.15,np.pi-.15,20)],.035,m['dark'])
    [lathe([(.04-.0,z),(.0,z+.12)],(kx-.70-.05*i,yb-1.02,2.05),mat('stm',(1,1,1),.9,emit=.3),n=8) if 0 else None for i,z in enumerate((0,.2))]
    # dresser
    dx=X(18.6); box((dx,yb-.55,.62),(3.4,.95,1.24),m['wood2'],bev=.05); [box((dx+q,yb-1.05,.62),(1.0,.05,.85),m['wood'],bev=.04) for q in(-1.08,0,1.08)]; box((dx,yb-.25,2.55),(3.4,.4,2.6),m['wood'],bev=.04); [box((dx,yb-.45,1.45+j*.80),(3.3,.5,.06),m['wood2'],bev=.01) for j in range(3)]
    for j in range(3):
        for i in range(6): c=((.88,.86,.80),(.20,.34,.52),(.86,.70,.42))[r.integers(0,3)]; o=lathe([(0,.02),(.16,.03),(.24,.06),(.25,.04),(0,0)],(0,0,0),mat('pt%d%d'%(j,i),c,.25,coat=.8),n=30); o.rotation_euler=(math.radians(80),0,0); o.location=(dx-1.35+i*.54,yb-.50,1.76+j*.80)
    # the kitchen table, and everything that isn't a kitchen: a noise for every line
    y=Y(10.6,.8); 
    for tx,wd in((X(6.4),5.2),(X(17.8),5.2)):
        box((tx,y,.80),(wd,1.35,.12),m['cream'],bev=.04); [box((tx+a*(wd/2-.2),y+b*.5,.38),(.16,.16,.76),m['wood'],bev=.02) for a in(-1,1) for b in(-1,1)]
    tx=X(6.4); [lathe([(0,.02),(.10,.03),(.17,.13),(.18,.12),(0,0)],(tx-2.1+i*.42,y+.1*(i%2),.87),mat('cc%d'%i,((.24,.12,.05),(.88,.84,.76))[i%2],.8,bump=(30,.6)),n=24) for i in range(4)]
    for i in range(5): lathe([(0,.10+.05*i),(.03,.10+.05*i),(.07+.02*i,.05*i),(.10+.025*i,0),(0,.02)],(tx+.0+i*.42,y+.05,.87),m['brass'],n=26)
    box((tx+2.15,y,.95),(.5,.7,.16),mat('bk',(.40,.06,.05),.7),bev=.03)
    tx=X(17.8); D=mat('cv',(.72,.64,.48),.95,bump=(50,.5)); o=lathe([(0,.62),(.55,.62),(.55,-.62),(0,-.62)],(0,0,0),D,n=20); o.rotation_euler=(0,math.radians(90),0); o.location=(tx-1.3,y,1.55); [box((tx-1.3+s*.72,y,1.15),(.08,.9,.62),m['wood'],bev=.02) for s in(-1,1)]; tube([(tx-.56,y,1.55),(tx-.35,y,1.55),(tx-.35,y-.1,1.85),(tx-.15,y-.1,1.85)],.035,m['iron'])
    box((tx+.6,y,1.15),(.9,.06,.6),mat('dd',CO[3],.4,coat=.5),bev=.02); box((tx+.6,y+.05,1.15),(1.1,.05,.78),m['wood2'],bev=.02); lathe([(0,.04),(.04,0),(0,-.04)],(tx+.9,y-.08,1.12),m['brass'],n=12); lathe([(0,.0),(.18,0),(.24,.34),(.20,.36),(0,.02)],(tx+1.9,y,.87),m['tin'],n=30); [tube([(tx+1.9+.07*np.cos(a),y+.07*np.sin(a),1.0),(tx+1.9+.20*np.cos(a),y+.2*np.sin(a),1.65)],.02,m['wood']) for a in(0.3,2.2,4.4)]
    # thunder, hung on two ropes
    sx=X(22.0); v=[]; nx,nz=10,18
    for j in range(nz): 
        for i in range(nx): v.append((sx-.62+1.24*i/(nx-1),Y(8.4)+.09*np.sin(j*.9)+.05*np.sin(i*.8),.75+2.2*j/(nz-1)))
    mesh('thunder',v,[(j*nx+i,j*nx+i+1,(j+1)*nx+i+1,(j+1)*nx+i) for j in range(nz-1) for i in range(nx-1)],m['tin']); [tube([(sx+s*.5,Y(8.4),2.95),(sx+s*.5,Y(8.4),4.9)],.02,m['cream']) for s in(-1,1)]; tube([(sx-.8,Y(8.4),4.0),(sx+.8,Y(8.4),4.0)],.06,m['wood'])
    [box((sx+s*.85,Y(8.4),2.0),(.12,.14,4.0),m['wood2'],bev=.02) for s in(-1,1)]
    tray(X(3.3),Y(13.4),2.0,1.0,m,m['gravel']); tray(X(20.6),Y(13.4),2.0,1.0,m,mat('sw',(.70,.62,.30),.95,noise=(12,(.50,.42,.16)),bump=(40,1.)))
    for x in(8.9,15.1): lathe([(0,.34),(.26,.22),(.32,0),(.30,-.02),(0,.1)],(X(x),yb-1.0,4.55),mat('sh',(.16,.34,.30),.4,coat=.5),n=30); lathe([(0,.08),(.09,0),(0,-.09)],(X(x),yb-1.0,4.50),mat('blb',(1,.8,.5),.3,emit=6,emitcol=(1,.68,.34)),n=16); tube([(X(x),yb-1.0,4.85),(X(x),yb-1.0,5.9)],.02,m['dark']); point((X(x),yb-1.6,4.1),210,(1,.72,.42),.35)
    p,al=finish(S,out,1.0,.50); B=A((12,10,20.)); Image.fromarray(np.clip(p*al+B*(1-al),0,255).astype(np.uint8)).save(out)
def group(fn,sc,x,y,z=0):
    pre=set(bpy.context.collection.objects); fn(); r=bpy.data.objects.new('g',None); bpy.context.collection.objects.link(r)
    for o in list(bpy.context.collection.objects):
        if o not in pre and o is not r and o.parent is None: o.parent=r
    r.scale=(sc,)*3; r.location=(x,y,z)
def scene_harbour_moon(S,out):
    """a small dark moon with one street on it, and somebody listening"""
    W,H=1280,800; reset(S,(W,H),True); world((.10,.11,.24),.45); bpy.context.scene.view_settings.exposure=.55; m=hm()
    f=F((-7,-5,-4.4),(7,5,1.2),110); r=np.random.default_rng(4); f.add(f.ell((0,0,-2.6),(6.2,4.4,2.6)),.1)
    for _ in range(26): a=r.uniform(0,2*np.pi); f.add(f.ell((r.uniform(3.6,5.6)*np.cos(a),r.uniform(2.6,3.9)*np.sin(a),-2.0-r.uniform(-.7,1.6)),(r.uniform(.7,1.5),r.uniform(.7,1.4),r.uniform(.5,1.1))),.3)
    for q in((-3.9,-2.2,-.45,.7),(3.4,-2.7,-.7,.8),(4.4,.8,-.4,.6),(-4.6,.9,-.6,.8)): f.cut(f.ell(q[:3],(q[3],q[3]*.8,q[3]*.45)),.12)
    f.mesh('moon',mat('mn',(.21,.20,.27),.95,noise=(1.4,(.13,.12,.19)),bump=(8,.7)))
    box((0,-.55,-.06),(8.0,1.2,.16),m['step'],bev=.05); xs=np.linspace(-3.4,3.4,7)
    for i,x in enumerate(xs): door(x,.15,m,CO[(5,0,1,2,3,4,0)[i]],i,.46)
    for i,x in enumerate((xs[:-1]+xs[1:])/2): group(lambda: lamp(0,0,m,3.3,lit=False),.42,x,-.75)
    tube([(5.0,1.5,-.3),(5.0,1.5,4.0)],.05,m['iron']); [tube([(5.0-s*.9,1.5,-.2),(5.0,1.5,3.2)],.02,m['iron']) for s in(-1,1)]; tube([(5.0,1.5,3.95),(1.6,1.6,3.0),(-4.8,1.6,3.6)],.015,m['brass']); tube([(-4.8,1.6,-.5),(-4.8,1.6,3.6)],.05,m['iron']); [tube([(5.0-q,1.5,3.9-.0),(5.0-q,1.5,3.3)],.02,m['brass']) for q in(.0,.25,.5)]
    spot('crackle',(-.95,-1.9,-.10),.20,.35); spot('tuned',(.05,-1.75,-.10),.24,0); spot('asyou',(1.05,-1.9,-.10),.23,-.3)
    area((-9,-6,8),(0,0,0),4,1500,(.62,.70,1)); area((8,5,3),(0,0,0),3,1500,(.55,.48,1)); area((0,-9,2.5),(0,-1,.3),1.6,520,(1,.74,.46)); point((0,-1.6,.9),40,(1,.70,.40),.2); cam((0,-18.5,3.2),(0,0,.10),50); render('/tmp/work/_hm.png')
    bg=stars_bg(W,H,71,[(6,8,26),(12,16,50),(26,24,76),(70,46,110)]); comp('/tmp/work/_hm.png',bg,out,.45)
def scene_harbour_quarter(S,out):
    """a quarter to seven"""
    W,H=1280,800; reset(S,(W,H),True); world((.13,.11,.22),.5); bpy.context.scene.view_settings.exposure=.45; m=hm(); floorw(m,(.27,.14,.08),4.2,-6,-10,10,3); box((0,4.3,4),(22,.3,9),mat('wb',(.06,.07,.19),.85,bump=(14,.3)),bev=0)
    for s in(-1,1):
        for i in range(14): xx=s*(3.3+i*.40); tube([(xx,3.9-.14*(i%2),8),(xx+s*.04,3.8-.14*(i%2),3.4),(xx,3.85-.14*(i%2),0)],.24,mat('ct%d'%(i%2),(.38,.05,.07) if i%2 else (.29,.035,.05),.8,sheen=.5))
    theset(0,2.6,m,1.36); spot('meanwhile',(-1.75,.6,0),.86,.30); spot('asyou',(1.75,.6,0),.86,-.30); spot('crackle',(3.7,.2,0),.66,-.45); spot('tuned',(-3.8,.3,0),.88,.45)
    for i,x in enumerate((-4.9,-2.5,0.0,2.5,4.9)): spot(('asyou','tuned','crackle','meanwhile','tuned')[i],(x,-4.3-.25*(i%2),-2.05 if i!=2 else -1.55),.92 if i!=2 else .8,math.pi+(.12*(2-i)))
    point((0,-.4,5.4),520,(1,.72,.40),.5); area((-7,-6,7),(0,1,1.5),2.5,520,(1,.78,.52)); area((7,1,6),(0,0,1),3,420,(.60,.52,1)); cam((0,-12.6,3.3),(0,1,1.95),46); render('/tmp/work/_hq.png')
    im=Image.open('/tmp/work/_hq.png').convert('RGBA'); a=np.asarray(im).astype(np.float32); al=a[...,3:]/255; Image.fromarray(np.clip(a[...,:3]*al+A((10,9,22.))*(1-al),0,255).astype(np.uint8)).save(out)
def scene_harbour_door(S,out):
    """number nine, open, with the light on"""
    W,H=1280,800; reset(S,(W,H),True); world((.07,.08,.20),.45); bpy.context.scene.view_settings.exposure=.55; m=hm(); cobbles(m,-9,9,3.0,-5.5,4)
    box((0,3.6,.0),(18,1.4,.2),m['step'],bev=.04); door(0,3.4,m,CO[2],9,2.0,openly=1.75,arch=True); door(-6.6,3.6,m,CO[1],7,1.8); door(6.6,3.6,m,CO[3],11,1.8)
    box((0,5.6,3),(3.2,.1,6.2),mat('glow',(.9,.50,.16),.6,emit=.55,emitcol=(1,.46,.12)),bev=0); spot('meanwhile',(.12,2.75,.42),.80,.05); spot('crackle',(1.9,.4,.05),.64,2.5); spot('asyou',(-3.4,1.3,.05),.78,1.2); spot('tuned',(4.6,1.5,.05),.80,-1.1)
    point((0,3.0,4.0),200,(1,.66,.30),.4); point((0,1.4,1.2),110,(1,.62,.28),.4)
    for x in(-3.4,3.4): lamp(x,2.6,m,4.3)
    area((-8,-7,8),(0,0,1),4,520,(.55,.62,1)); area((7,-6,3),(0,1,1),3,240,(.7,.6,1)); cam((-1.0,-11.5,2.9),(.1,2,2.35),50); render('/tmp/work/_hd.png')
    bg=stars_bg(W,H,77,[(6,8,26),(12,16,50),(26,24,76),(60,42,104)]); comp('/tmp/work/_hd.png',bg,out,.5)
if __name__=='__main__': a=sys.argv; globals()[a[1]](int(a[2]),a[3])
