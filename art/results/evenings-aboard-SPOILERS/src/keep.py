# Keepsakes from the newest places, the sideboard they stand on, and a games table.
import sys,math; sys.path.insert(0,'.')
from kit import *
import bpy,numpy as np
which=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else sys.argv[1:]
def prim(kind,mt,loc=(0,0,0),rot=(0,0,0),scale=(1,1,1),bev=0,smooth=True,**k):
    getattr(bpy.ops.mesh,'primitive_%s_add'%kind)(location=loc,rotation=rot,**k); o=bpy.context.object; o.scale=scale; o.data.materials.append(mt)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if bev: m=o.modifiers.new('b','BEVEL'); m.width=bev; m.segments=3
    if smooth: o.data.shade_smooth()
    if kind=='cube': 
        m=o.modifiers.new('w','WEIGHTED_NORMAL')
    return o
def box(mt,c,s,bev=.02,rot=(0,0,0)): return prim('cube',mt,c,rot,tuple(x/2 for x in s),bev,size=2)
def cyl(mt,c,r,h,rot=(0,0,0),bev=0,v=48): return prim('cylinder',mt,c,rot,(1,1,1),bev,radius=r,depth=h,vertices=v)
def ball(mt,c,r,s=(1,1,1)): return prim('uv_sphere',mt,c,(0,0,0),s,radius=r,segments=48,ring_count=24)
def tor(mt,c,R,r,rot=(0,0,0)): return prim('torus',mt,c,rot,major_radius=R,minor_radius=r,major_segments=64,minor_segments=20)
def tube(mt,pts,r,closed=False,taper=None):
    c=bpy.data.curves.new('t','CURVE'); c.dimensions='3D'; c.bevel_depth=r; c.bevel_resolution=6; s=c.splines.new('NURBS'); s.points.add(len(pts)-1)
    for i,p in enumerate(pts): s.points[i].co=(*p,1); s.points[i].radius=1 if taper is None else taper[i]
    s.use_endpoint_u=not closed; s.use_cyclic_u=closed; s.order_u=4; o=bpy.data.objects.new('t',c); bpy.context.collection.objects.link(o); c.materials.append(mt); return o
def lathe(mt,prof,c=(0,0,0),n=64):
    P=np.array(prof); a=np.linspace(0,2*math.pi,n,endpoint=False); V=[(c[0]+r*math.cos(t),c[1]+r*math.sin(t),c[2]+z) for r,z in P for t in a]; F=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(len(P)-1) for j in range(n)]
    return mesh('l',V,F,mt)
def stage(w,h,px,tilt,mid,samples=96):
    s=reset(samples,(int(w*px),int(h*px)),True,4); world((.55,.42,.46),.42)
    s.cycles.film_transparent_glass=True; d=9; c=cam((0,-d*math.cos(tilt),mid+d*math.sin(tilt)),(0,0,mid),ortho=max(w,h))
    area((-3,-3.5,5),(0,0,0),1.6,420,(1,.83,.62)); area((3.5,-2,3),(0,0,0),2.5,90,(.62,.66,1)); area((0,3,4),(0,0,.4),2,160,(1,.8,.6)); return s
M=dict(
 brass=lambda:mat('brass',(.78,.50,.17),.28,metal=1,bump=(18,.15)), copper=lambda:mat('cu',(.90,.40,.20),.25,metal=1), steel=lambda:mat('st',(.72,.74,.78),.24,metal=1),
 wood=lambda:mat('wd',(.17,.065,.040),.42,noise=(5,(.10,.035,.025)),coat=.35,bump=(30,.12)), dark=lambda:mat('dk',(.055,.035,.04),.5), clay=lambda:mat('cl',(.52,.24,.13),.8,noise=(7,(.42,.17,.09)),bump=(24,.35)),
 paper=lambda:mat('pp',(.86,.76,.58),.85,bump=(9,.7)), leaf=lambda:mat('lf',(.10,.36,.12),.45,sss=.2), glass=lambda:mat('gl',(.80,.93,.96),.04,trans=1), water=lambda:mat('wa',(.35,.62,.72),.05,trans=.85))
def spoon():
    s=stage(2.2,2.2,160,math.radians(48),0); m=mat('sp',(.80,.72,.58),.32,metal=1); f=F((-1.1,-.6,-.3),(1.1,.6,.4),190)
    a=f.ell((-.62,0,.05),(.36,.25,.14)); f.add(a,.01); f.cut(f.ell((-.62,0,.17),(.31,.205,.16)),.02); f.add(f.cap((-.30,0,.05),(.30,0,.10),.045,.035),.06); f.add(f.cap((.30,0,.10),(.92,0,.06),.035,.075),.05); f.d=np.maximum(f.d,np.abs(f.P[...,2]-.06)-.13)
    o=f.mesh('s',m); o.rotation_euler=(0,0,math.radians(38))
def jar():
    s=stage(2,2.3,150,math.radians(30),.85); c=M['clay'](); lathe(c,[(0,0),(.42,.0),(.62,.35),(.70,.75),(.60,1.15),(.40,1.35),(.42,1.52),(.47,1.60),(.41,1.60),(.34,1.45),(.34,1.38)]); cyl(M['water'](),(0,0,1.47),.37,.02)
    t=mat('band',(.80,.58,.36),.8)
    for z,r in((.78,.705),(.86,.70)): tor(t,(0,0,z),r-.01,.018)
def tag():
    s=stage(2.2,2.2,160,math.radians(60),0); b=M['brass'](); o=cyl(b,(0,0,0),.72,.10,bev=.03,rot=(0,0,0),v=96); h=cyl(M['dark'](),(0,.48,.03),.10,.09); tor(b,(0,0,.05),.60,.022)
    c=mat('cord',(.62,.10,.10),.8); tube(c,[(0,.48,.10),(.10,.70,.12),(.42,.92,.03),(.55,.70,.02),(.30,.62,.04),(-.02,.80,.05),(-.35,.98,.03)],.035)
def coil():
    s=stage(2.2,2.0,160,math.radians(32),.42); t=np.linspace(0,1,260); a=t*2*math.pi*6.0; P=[(-.75+1.5*u,.42*math.sin(x),.46+.42*math.cos(x)) for u,x in zip(t,a)]
    P=[(-1.0,-.25,.06),(-.85,.1,.3)]+P+[(.85,.15,.35),(1.02,-.25,.06)]; o=tube(M['copper'](),P,.062); 
def cutting():
    s=stage(1.9,2.6,140,math.radians(24),1.0); lathe(M['glass'](),[(0,0),(.40,0),(.46,.08),(.46,.70),(.36,.92),(.36,1.05),(.40,1.10),(.33,1.10),(.31,.92),(.41,.68),(.41,.10),(0,.06)]); lathe(M['water'](),[(0,.07),(.40,.09),(.40,.58),(0,.58)])
    st=mat('stem',(.20,.45,.30),.5); tube(st,[(.05,0,.15),(-.04,0,.6),(.05,0,1.1),(-.03,.02,1.6),(.06,0,1.95)],.035,taper=[1,1,.9,.7,.5]); g=mat('glow',(.25,.80,.55),.4,emit=.7,emitcol=(.2,.9,.6))
    for z,sd,l in((1.12,1,.55),(1.35,-1,.60),(1.58,1,.48),(1.78,-1,.38)):
        pts=[(0,0,z),(sd*l*.5,-.05,z+l*.42),(sd*l,-.12,z+l*.35)]; tube(st,pts,.018); lf=F((-1,-.5,.9),(1,.5,2.5),110); q=np.array(pts[2]); lf.d=lf.ell(q,(.24,.12,.13)); lf.mesh('lf',M['leaf']()); ball(g,(pts[2][0],pts[2][1]-.12,pts[2][2]+.05),.035)
    for x in(-.12,.02,.16): tube(st,[(.03,0,.32),(x,.02,.2),(x*1.6,0,.10)],.012)
def bun():
    s=stage(2.5,1.8,150,math.radians(35),.40); p=M['paper'](); f=F((-1,-.8,-.1),(1,.8,1.1),130); f.add(f.ell((0,0,.42),(.64,.52,.42)),.01)
    for sx in(-1,1): f.add(f.cap((sx*.52,0,.42),(sx*.90,0,.52),.12,.24),.10)
    n=np.sin(f.P[...,0]*21+f.P[...,1]*9)*.012+np.sin(f.P[...,1]*27-f.P[...,2]*13)*.010; f.d=f.d+n; f.mesh('b',p); c=mat('str',(.62,.12,.10),.7); tube(c,[(.03+.02*math.sin(a),.56*math.cos(a),.42+.46*math.sin(a)) for a in np.linspace(0,2*math.pi,24)],.022,True)
    tube(c,[(0,-.10,.88),(-.18,-.12,1.02),(-.24,-.16,.90),(0,-.12,.88),(.20,-.10,1.03),(.27,-.16,.90),(.02,-.12,.88)],.020)
def tomato():
    s=stage(1.9,1.8,170,math.radians(34),.50); f=F((-1,-1,-.1),(1,1,1.2),130); x,y=f.P[...,0],f.P[...,1]; f.d=f.ell((0,0,.5),(.68,.66,.50))+.030*np.cos(5*np.arctan2(y,x))*np.clip(np.hypot(x,y),0,.5); f.cut(f.ell((0,0,1.06),(.22,.22,.14)),.14); f.mesh('t',mat('tm',(.80,.06,.025),.18,sss=.25,coat=.6))
    g=M['leaf'](); tube(g,[(0,0,.88),(.02,0,1.05),(.12,.02,1.16)],.045)
    for k in range(5):
        a=k*1.2566+.3; tube(g,[(0,0,.93),(.17*math.cos(a),.17*math.sin(a),1.0),(.38*math.cos(a),.38*math.sin(a),.95),(.50*math.cos(a),.50*math.sin(a),.84)],.05,taper=[1,1.1,.7,.1])
def star():
    s=stage(2.1,2.2,150,math.radians(22),.85); g=mat('bg',(.10,.26,.75),.06,trans=.55,coat=1,emit=.12,emitcol=(.1,.3,1)); b=M['brass'](); n=16; V=[(0,-.24,.95),(0,.24,.95)]
    for k in range(n): r=.82 if k%4==0 else (.52 if k%2==0 else .27); a=k*2*math.pi/n+math.pi/2; V.append((r*math.cos(a),0,.95+r*math.sin(a)))
    Fz=[]; 
    for k in range(n): a,c=2+k,2+(k+1)%n; Fz+= [(0,c,a),(1,a,c)]
    mesh('s',V,Fz,g,False); cyl(b,(0,0,.06),.40,.12,bev=.03); cyl(b,(0,0,.18),.10,.2); ball(b,(0,-.24,.95),.09)
def plate():
    s=stage(2.0,1.3,150,math.radians(35),.25); w=M['wood'](); b=M['brass'](); box(w,(0,0,.14),(1.5,.55,.28),.05); o=box(b,(0,-.06,.36),(1.30,.50,.06),.02,(math.radians(28),0,0)); e=mat('ink',(.05,.03,.02),.6)
    for i,(x0,x1) in enumerate(((-.48,.48),(-.30,.30))): box(e,((x0+x1)/2,-.10+-.10*i,.395-.05*i),(x1-x0,.035,.02),.004,(math.radians(28),0,0))
def sideboard():
    s=stage(8.2,3.0,96,math.radians(40),.72); w=mat('wd',(.13,.05,.032),.75,noise=(5,(.08,.03,.022)),bump=(30,.12)); b=M['brass'](); d=M['dark']()
    box(w,(0,0,1.34),(7.9,1.25,.14),.05); box(w,(0,.05,.70),(7.6,1.1,1.16),.04); box(d,(0,0,.08),(7.3,.95,.14),.02); r=mat('run',(.16,.02,.04),.95,noise=(40,(.21,.035,.045)),sheen=.12); box(r,(0,-.02,1.415),(7.2,.72,.02),.005)
    for sx in(-1,1): tor(mat('fr',(.72,.52,.26),.8),(sx*3.6,-.02,1.42),.02,.02)
    for k in range(4):
        x=-2.85+k*1.9; box(w,(x,-.52,.72),(1.72,.06,.96),.03); box(d,(x,-.552,.72),(1.50,.02,.76),.02); box(w,(x,-.565,.72),(1.44,.03,.70),.03); ball(b,(x+(.55 if k%2==0 else -.55),-.62,.76),.055)
    box(b,(0,-.632,1.335),(7.9,.015,.03),.004)
def table():
    s=stage(4.6,3.4,110,math.radians(42),.70); w=M['wood'](); b=M['brass'](); d=M['dark'](); fe=mat('felt',(.05,.20,.16),1,noise=(60,(.07,.26,.20)),sheen=.4)
    cyl(w,(0,0,1.22),1.72,.14,bev=.05,v=96); cyl(fe,(0,0,1.30),1.50,.02,v=96); tor(b,(0,0,1.30),1.51,.02); cyl(w,(0,0,.62),.20,1.1); 
    for k in range(4): a=k*math.pi/2+math.pi/4; tube(w,[(0,0,.35),(.5*math.cos(a),.5*math.sin(a),.25),(.98*math.cos(a),.98*math.sin(a),.06)],.09)
    for x,y in((-1.9,-.75),(1.9,-.75)):
        cyl(w,(x*1.0,y,.72),.36,.10,bev=.03); cyl(mat('cush%f'%x,(.36,.07,.09),.9,sheen=.5),(x,y,.80),.33,.09,bev=.04)
        for k in range(3): a=k*2.094+.5; tube(w,[(x+.2*math.cos(a),y+.2*math.sin(a),.68),(x+.30*math.cos(a),y+.30*math.sin(a),.02)],.045)
    # on it: a board, a heap of stones, darts, a tin whistle's worth of odds and ends
    box(mat('bd',(.62,.42,.22),.5,bump=(20,.1)),(-.42,.18,1.35),(1.05,.95,.07),.02,(0,0,.18))
    for i in range(5):
        for j in range(5):
            if(i+j)%2==0: x,y=(i-2)*.19,(j-2)*.17; c,s_=math.cos(.18),math.sin(.18); box(mat('sq%d%d'%(i,j),(.20,.09,.05),.5),(-.42+x*c-y*s_,.18+x*s_+y*c,1.388),(.185,.165,.012),0,(0,0,.18))
    g=np.random.default_rng(4)
    for k in range(13): x,y=g.normal(.62,.17),g.normal(-.42,.13); col=[(.55,.56,.60),(.36,.38,.44),(.70,.62,.52)][k%3]; ball(mat('st%d'%k,col,.55),(x,y,1.36+.05*(k%2)),.085,(1.1,.9,.6))
    for k in range(3): x=.35+k*.20; tube(b,[(x,.35,1.34),(x+.13,.62,1.35)],.026); tube(M['steel'](),[(x-.05,.24,1.33),(x,.35,1.34)],.010); box(mat('fl%d'%k,[(.25,.55,.85),(.9,.4,.15),(.25,.55,.85)][k],.7),(x+.16,.68,1.37),(.10,.14,.012),.003,(0,.5,-.45))
    t=mat('tri',(.80,.82,.86),.2,metal=1); tube(t,[(-.75,-.78,1.34),(-.35,-.95,1.34),(-.32,-.95,1.34),(-.42,-.55,1.34),(-.45,-.52,1.34),(-.72,-.70,1.34)],.028)
    lathe(M['clay'](),[(0,0),(.12,0),(.18,.12),(.13,.24),(.14,.28),(.10,.28)],(1.10,.12,1.31)); box(M['paper'](),(-1.12,-.25,1.32),(.34,.26,.02),.004,(0,0,.5))
for k in which:
    globals()[k](); render('/tmp/work/keep/%s.png'%k); print('OK',k)
