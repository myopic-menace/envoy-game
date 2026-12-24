import sys; sys.path.insert(0,'/tmp/work/art3d')
from harbour import *
R_=np.random.default_rng
PAL=[(.42,.10,.08),(.55,.34,.09),(.12,.26,.32),(.26,.32,.12),(.34,.16,.32),(.60,.50,.36),(.14,.18,.36),(.50,.22,.10)]
def hut():
    m=hm(); m['st']=[mat('hs%d'%i,tuple(A((.34,.30,.28))*k),.9,noise=(3,tuple(A((.24,.21,.21))*k)),bump=(8,.7)) for i,k in enumerate((.8,.95,1.1,1.25))]; m['tile']=[mat('tl%d'%i,c,.3,coat=.7,bump=(6,.1)) for i,c in enumerate(((.10,.30,.34),(.13,.37,.40),(.78,.72,.58)))]; return m
def stones(m,x0,x1,y,z0,z1,seed,skip=()):
    r=R_(seed); z=z0
    while z<z1-.05:
        h=min(r.uniform(.34,.52),z1-z); x=x0-r.uniform(0,.5)
        while x<x1:
            w=r.uniform(.5,1.15); a,b=max(x,x0),min(x+w,x1); c=(a+b)/2
            if b-a>.08 and not any(s[0]<c<s[1] and s[2]<z+h/2<s[3] for s in skip): box((c,y+r.uniform(-.03,.03),z+h/2),(b-a-.03,.3,h-.03),m['st'][r.integers(0,4)],bev=.07)
            x+=w
        z+=h
def coat(x,y,z,h,w,c,i): tube([(x,y,z),(x,y-.04,z-.18),(x+.02,y-.08,z-h*.55),(x,y-.06,z-h)],[.05,w*.62,w*.92,w] if 0 else w*.8,mat('co%d'%i,c,.9,sheen=.4,bump=(30,.5))); ring((x,y-.02,z-.12),w*.7,.05,mat('cl%d'%i,tuple(A(c)*.6),.9))
def boots(x,y,s,c,i,k=2): [(lathe([(0,.42*s),(.11*s,.42*s),(.12*s,.1*s),(.14*s,0),(0,0)],(x+j*.26*s,y,0),mat('bt%d'%i,c,.6,coat=.3),n=16),lathe([(0,.12*s),(.10*s,.10*s),(.15*s,.02*s),(.15*s,0),(0,0)],(x+j*.26*s,y-.14*s,0),mat('bt%d'%i,c,.6,coat=.3),n=16)) for j in range(k)]
def glow(n,c,e): return mat(n,c,.4,emit=e,emitcol=c)
def lantern(x,y,z,m,p=120): lathe([(0,.30),(.12,.28),(.13,.02),(0,0)],(x,y,z),glow('ln%.2f'%x,(1,.60,.24),2.4),n=14); lathe([(0,.16),(.05,.13),(.17,0),(0,0)],(x,y,z+.29),m['iron'],n=14); lathe([(0,.05),(.16,.05),(.16,0),(0,0)],(x,y,z-.05),m['iron'],n=14); point((x,y-.4,z+.1),p,(1,.66,.34),.2)
def stove(x,y,m,s=1.):
    box((x,y,.10*s),(3.0*s,1.7*s,.2*s),m['stone'],bev=.05); n=7
    for j in range(5):
        for i in range(n): w=2.5*s/n; box((x-1.25*s+(i+.5)*w,y-.62*s,(.42+j*.40)*s),(w-.02,.16*s,.38*s),m['tile'][2 if (i+j)%2==0 else (i*3+j)%2],bev=.03)
    box((x,y+.05,1.2*s),(2.5*s,1.2*s,2.0*s),m['tile'][0],bev=.04); box((x,y,2.28*s),(2.8*s,1.6*s,.16*s),m['stone'],bev=.05)
    box((x,y-.74*s,.86*s),(1.05*s,.10*s,.90*s),m['iron'],bev=.05); box((x,y-.80*s,.86*s),(.74*s,.05*s,.56*s),glow('fire',(1,.36,.08),3.2),bev=.03); [tube([(x+i*.18*s,y-.85*s,.58*s),(x+i*.18*s,y-.85*s,1.14*s)],.022*s,m['iron']) for i in(-1,0,1)]
    tube([(x,y+.1,2.3*s),(x,y+.1,3.3*s),(x+.0,y+.15,6.6*s)],.24*s,m['iron']); [ring((x,y+.1,z*s),.27*s,.05*s,m['brass']) for z in(2.6,3.6)]; point((x,y-1.7*s,.8*s),210*s,(1,.46,.16),.3)
def pot(x,y,z,m,s=1.): lathe([(0,.44*s),(.05*s,.42*s),(.07*s,.36*s),(.40*s,.34*s),(.46*s,.28*s),(.44*s,.06*s),(.34*s,0),(0,0)],(x,y,z),mat('po',(.50,.13,.07),.3,coat=.8),n=40); [ring((x+q*.47*s,y,z+.24*s),.07*s,.022*s,m['iron']) for q in(-1,1)]
def book(x,y,z,m,s=1.):
    for q in(-1,1): o=box((x+q*.30*s,y,z),(.60*s,.78*s,.07*s),mat('pg',(.90,.84,.68),.8),bev=.02); o and setattr(o,'rotation_euler',(0,q*.10,0)); [box((x+q*.30*s,y+.26*s-i*.10*s,z+.05*s),(.42*s,.016*s,.004),m['dark'],bev=0) for i in range(6)]
    box((x,y,z-.05*s),(1.28*s,.84*s,.04*s),mat('bkc',(.30,.07,.05),.6),bev=.02)
def room_halfway_room(S,out):
    reset(S,(1152,768)); m=hut(); x0,x1=X(.8),X(23.2); yb=Y(5.6); yf=Y(14.6); r=R_(6); floorw(m,(.30,.17,.09),yb,yf,x0,x1,5); H=walls(m,mat('wb',(.20,.17,.17),.9,bump=(10,.4)),yb,yf,x0,x1)
    dx=X(21.2); wx=X(5.5); stones(m,x0,x1,yb-.08,0,H-.15,3,[(dx-1.0,dx+1.0,0,2.9),(wx-1.0,wx+1.0,1.45,3.4)])
    [box((x,yb-.7,H-.05),(.34,1.8,.34),m['wood2'],bev=.05) for x in np.linspace(x0+1.2,x1-1.2,7)]
    stove(0,yb-1.0,m,1.12); pot(.62,yb-1.25,2.62,m,1.1)
    # the window, with the weather in it
    box((wx,yb-.10,2.42),(1.9,.05,1.8),glow('wea',(.95,.33,.12),1.2),bev=0); [box((wx,yb-.26,z),(2.2,.30,.16),m['wood'],bev=.03) for z in(1.46,3.38)]; [box((wx+q,yb-.24,2.42),(.14,.22,1.9),m['wood'],bev=.02) for q in(-1.02,0,1.02)]; box((wx,yb-.24,2.42),(2.0,.16,.09),m['wood'],bev=.02); point((wx,yb-1.4,2.3),120,(1,.45,.22),.5); lathe([(0,0),(.11,0),(.14,.22),(.12,.24),(0,.05)],(wx+.45,yb-.42,1.55),m['cream'],n=20)
    # the shelves: take what you need, and leave what you've got
    px=X(2.6); box((px,yb-.35,1.75),(2.5,.5,3.5),m['wood2'],bev=.04); box((px,yb-.62,1.75),(2.3,.06,3.2),m['dark'],bev=0)
    for j in range(4):
        box((px,yb-.70,.36+j*.80),(2.4,.52,.07),m['wood'],bev=.01); x=px-1.02
        while x<px+.95:
            w=r.uniform(.11,.19); h=r.uniform(.24,.56); c=PAL[r.integers(0,8)]; k=r.integers(0,3); M=mat('ti%d%.2f'%(j,x),c,.35 if k else .8,metal=.5 if k==1 else 0,coat=.4)
            lathe([(0,h),(w*.9,h),(w,h-.04),(w,.02),(0,0)],(x+w,yb-.78,.40+j*.80),M,n=18) if k else box((x+w,yb-.76,.40+j*.80+h/2),(w*1.8,.3,h),M,bev=.02); x+=2*w+r.uniform(.03,.12)
    # the visitors' book, on what used to be a packing case
    lx=X(8.0); box((lx,yb-1.0,.55),(1.3,.8,1.1),m['wood'],bev=.03); [box((lx,yb-1.42,z),(1.36,.06,.14),m['wood2'],bev=.02) for z in(.16,.92)]; book(lx,yb-1.02,1.20,m,1.0); lantern(lx+.52,yb-.72,1.12,m,70)
    # a notice, with a good many hands in it
    nx=X(9.35); box((nx,yb-.30,2.75),(1.0,.06,1.25),mat('nt',(.86,.78,.58),.9),bev=.01); [box((nx-.05+.04*(i%3),yb-.34,3.20-i*.15),(.70-.12*(i%2),.01,.035),mat('ink%d'%i,PAL[i%8],.9),bev=0) for i in range(7)]; [lathe([(0,.03),(.035,0),(0,-.03)],(nx+q*.42,yb-.35,3.30),m['brass'],n=10) for q in(-1,1)]
    # coats that people have left for other people, and boots for a number of kinds of feet
    cx=X(16.8); box((cx,yb-.30,3.15),(4.2,.12,.22),m['wood'],bev=.03)
    for i,(q,h,w) in enumerate(((-1.75,1.9,.24),(-1.10,1.2,.17),(-.50,2.2,.34),(.25,.62,.11),(.80,1.75,.26),(1.50,2.05,.30))): coat(cx+q,yb-.52,3.10,h,w,PAL[(i*3+1)%8],i)
    box((cx,yb-.62,.40),(4.3,.62,.10),m['wood'],bev=.03); [box((cx+q*2.0,yb-.62,.18),(.12,.55,.36),m['wood2'],bev=.02) for q in(-1,1)]; [boots(cx-1.8+i*.78,yb-1.22,(1.,1.35,.5,1.1,.75)[i],PAL[(i*5+2)%8],i,(2,2,2,3,2)[i]) for i in range(5)]
    # through to the bunks
    box((dx,yb-.06,1.45),(1.9,.06,2.9),mat('dk',(.05,.035,.04),1),bev=0); [box((dx+q*1.02,yb-.24,1.5),(.26,.40,3.0),m['wood2'],bev=.04) for q in(-1,1)]; box((dx,yb-.24,3.08),(2.5,.44,.28),m['wood2'],bev=.04)
    for i in range(6): xx=dx+.18+i*.13; tube([(xx,yb-.36-.05*(i%2),2.94),(xx+.05,yb-.38-.05*(i%2),1.5),(xx+.02,yb-.36-.05*(i%2),.1)],.075,mat('cu%d'%(i%2),PAL[2] if i%2 else tuple(A(PAL[2])*.8),.9,sheen=.4)); 
    point((dx-.3,yb+.1,1.6),20,(1,.6,.3),.2)
    # one long table
    ty=Y(11.1,.8); box((0,ty,.80),(9.6,1.45,.13),m['wood'],bev=.05); [box((0,ty+q*.48,.872),(9.5,.42,.02),m['wood2'],bev=.01) for q in(-1,0,1)]; [box((a*4.2,ty+b*.5,.38),(.22,.20,.76),m['wood2'],bev=.03) for a in(-1,0,1) for b in(-1,1)]; [box((0,ty+q*1.20,.42),(8.8,.44,.10),m['wood'],bev=.03) for q in(-1,1)]; [box((a*3.6,ty+q*1.2,.2),(.14,.4,.4),m['wood2'],bev=.02) for a in(-1,1) for q in(-1,1)]
    for i in range(8): c=PAL[(i*3)%8]; x=-4.0+i*1.13; y=ty+(.32 if i%2 else -.32); s=(1,.8,1.4,.45,1.1,.9,1.25,.7)[i]; lathe([(0,.03),(.16*s,.04),(.27*s,.17*s),(.25*s,.17*s),(.14*s,.07),(0,.06)],(x,y,.88),mat('bw%d'%i,c,.35,coat=.7),n=28)
    lantern(-1.6,ty,.93,m,60); lantern(2.6,ty+.05,.93,m,60); lathe([(0,.10),(.22,.09),(.26,.0),(0,0)],(.5,ty,.88),mat('br',(.50,.27,.10),.8,bump=(20,.6)),n=24)
    # a rug made of other rugs
    for i in range(9):
        for j in range(2): box((-4.0+i*1.0,Y(8.75+j*.62),.012),(.98,.70,.02),mat('rg%d%d'%(i,j),tuple(A(PAL[(i*2+j*3)%8])*.8),.95,bump=(40,.9)),bev=0)
    p,al=finish(S,out,.72,.62); B=A((12,10,20.)); Image.fromarray(np.clip(p*al+B*(1-al),0,255).astype(np.uint8)).save(out)
def room_halfway_beds(S,out):
    reset(S,(1152,768)); m=hut(); x0,x1=X(.8),X(23.2); yb=Y(5.6); yf=Y(14.6); r=R_(9); floorw(m,(.26,.15,.09),yb,yf,x0,x1,8); H=walls(m,mat('wb',(.34,.22,.13),.7,noise=(2,(.26,.16,.09)),bump=(10,.2)),yb,yf,x0,x1)
    for i in range(24): box((x0+.5+i*.93,yb-.02,3.2),(.88,.10,H-2.2),mat('pk%d'%(i%4),tuple(A((.36,.21,.11))*(.8+.12*(i%4))),.6,coat=.2,noise=(4,(.24,.13,.07))),bev=.02)
    # the stovepipe comes through here, and that's all of the heating there is
    tube([(x0+.1,yb-.55,4.35),(x1-.1,yb-.55,4.35)],.22,m['iron']); [ring((0,0,0),.25,.05,m['brass']) or (lambda o:(setattr(o,'rotation_euler',(0,math.radians(90),0)),setattr(o,'location',(q,yb-.55,4.35))))(bpy.context.collection.objects[-1]) for q in(-9,-5.2,-.6,3.8,9)]
    for i,q in enumerate((4.5,9.0,13.5)): door(X(q),yb-.12,m,PAL[(2,0,3)[i]],i+1,.98,frame=m['wood2'],arch=True); boots(X(q)-.95-.1*i,yb-1.3,(1.2,.55,.9)[i],PAL[(i*3+1)%8],i); boots(X(q)+.80,yb-1.35,(.7,1.1,.5)[i],PAL[(i*3+4)%8],i+5,(2,3,2)[i])
    # yours: it's more of a shelf
    bx=X(19.0); box((bx,yb-.62,.42),(3.9,1.25,.84),m['wood2'],bev=.04); [box((bx-1.0+q*2.0,yb-1.26,.42),(1.6,.05,.56),m['wood'],bev=.04) for q in(0,1)]; box((bx,yb-.64,.94),(3.7,1.15,.24),m['cream'],bev=.10)
    for i in range(7):
        for j in range(3): box((bx-.55+i*.36,yb-1.02+j*.36,1.09),(.35,.35,.07),mat('qq%d%d'%(i,j),PAL[(i*3+j*5)%8],.95,sheen=.3,bump=(40,.6)),bev=.03)
    lathe([(0,.20),(.34,.16),(.42,.02),(.3,-.06),(0,-.06)],(bx-1.42,yb-.62,1.14),mat('pw',(.88,.84,.76),.9),n=26); [box((bx+q*2.0,yb-.5,1.9),(.16,.9,3.8),m['wood2'],bev=.03) for q in(-1,1)]; tube([(bx-1.95,yb-1.0,3.5),(bx+1.95,yb-1.0,3.5)],.04,m['brass'])
    for q in(-1,1):
        for i in range(5): xx=bx+q*(1.82-i*.15); tube([(xx,yb-1.0-.06*(i%2),3.46),(xx+q*.05,yb-1.05-.06*(i%2),2.2),(xx,yb-1.0-.06*(i%2),1.1)],.09,mat('cv%d'%(i%2),(.36,.10,.10) if i%2 else (.28,.07,.08),.9,sheen=.4))
    for q in(6.75,11.25,16.2): lantern(X(q),yb-.42,2.5,m,120); box((X(q),yb-.28,2.42),(.10,.36,.08),m['iron'],bev=.01)
    for i in range(14): box((-6.5+i,Y(10.4),.012),(.98,1.9,.02),mat('ru%d'%i,tuple(A(PAL[(i*3)%8])*.75),.95,bump=(40,.9)),bev=0)
    sx=X(3.4); box((sx,Y(12.8),.35),(1.5,.8,.7),m['wood'],bev=.04); [box((sx+q*.2,Y(12.8),.80+.13*k),(1.1,.6,.12),mat('bl%d'%k,PAL[(k*3+2)%8],.95,sheen=.3),bev=.05) for k,q in enumerate((0,.1,-.1,.05))]
    bench(X(19.6),12.8,m,2.6)
    p,al=finish(S,out,.62,.58); B=A((12,10,20.)); Image.fromarray(np.clip(p*al+B*(1-al),0,255).astype(np.uint8)).save(out)
def storm_bg(W,H,seed,calm=False):
    b=stars_bg(W,H,seed,[(8,8,26),(24,16,50),(70,30,60),(150,60,50)] if not calm else [(10,14,36),(22,34,72),(60,70,110),(120,120,140)]).astype(np.float32)
    if not calm:
        r=R_(seed); yy,xx=np.mgrid[0:H,0:W].astype(np.float32); t=np.zeros((H,W),np.float32)
        for k in range(7): c=H*(.05+.10*k)+40*np.sin(xx/W*5+k*1.3)+22*np.sin(xx/W*13+k*2.1)-xx*.12+60; t+=np.exp(-((yy-c)/(10+6*k))**2)*(.95-.1*k)*(.6+.4*np.sin(xx/W*21+k*3))
        b+=t[...,None]*A((190,82,34),np.float32)*.75
    return b
def rockhut(m,open_=False,ships=True):
    f=F((-8,-6,-4.4),(8,6,1.4),110); r=R_(12); f.add(f.ell((0,0,-2.5),(6.8,4.8,2.5)),.1)
    for _ in range(30): a=r.uniform(0,2*np.pi); f.add(f.ell((r.uniform(4.2,6.2)*np.cos(a),r.uniform(3.,4.4)*np.sin(a),-2.0-r.uniform(-.6,1.6)),(r.uniform(.7,1.6),r.uniform(.7,1.4),r.uniform(.5,1.1))),.3)
    f.mesh('rock',mat('mn',(.24,.20,.22),.95,noise=(1.4,(.14,.12,.15)),bump=(8,.8)))
    stones(m,-1.9,1.9,-.9,-.1,1.55,21,[(-.42,.42,-.1,1.25),(-1.45,-.75,.5,1.05),(.75,1.45,.5,1.05)]); [box((q*1.9,.1,.7),(.3,2.2,1.6),m['st'][1],bev=.08) for q in(-1,1)]; box((0,1.1,.7),(3.8,.3,1.6),m['st'][0],bev=.05)
    for q in(-1,1): o=mesh('rf%d'%q,[(-2.3,q*1.55+.1,1.42),(2.3,q*1.55+.1,1.42),(2.3,.1,2.5),(-2.3,.1,2.5),(-2.3,q*1.55+.1,1.58),(2.3,q*1.55+.1,1.58),(2.3,.1,2.68),(-2.3,.1,2.68)],[[0,1,2,3],[4,5,6,7],[0,1,5,4],[1,2,6,5],[2,3,7,6],[3,0,4,7]],mat('rf',(.20,.24,.20),.8,noise=(3,(.12,.15,.13)),bump=(20,.8)),smooth=False)
    for x in(-1.1,1.1): box((x,-.92,.78),(.68,.10,.52),glow('w%.1f'%x,(1,.60,.22),3.0),bev=.01); [box((x+q,-1.02,.78),(.05,.05,.54),m['wood2'],bev=0) for q in(-.33,0,.33)]; box((x,-1.02,.78),(.7,.05,.05),m['wood2'],bev=0); point((x,-1.6,.6),14,(1,.6,.25),.1)
    box((0,-.92,.58),(.76,.08,1.26),glow('dr',(1,.62,.26),2.4) if open_ else mat('dr',(.42,.09,.06),.5,coat=.4),bev=.02); box((0,-1.25,-.02),(1.3,.6,.14),m['step'],bev=.04)
    tube([(1.0,.2,2.2),(1.0,.2,3.4)],.16,m['iron']); lathe([(0,.16),(.05,.13),(.26,0),(0,0)],(1.0,.2,3.42),m['iron'],n=16)
    tube([(-3.2,-.8,-.4),(-3.2,-.8,2.6)],.05,m['iron']); lathe([(0,.32),(.16,.28),(.18,.04),(0,0)],(-3.2,-.8,2.55),glow('amb',(1,.48,.10),6 if not open_ else 1.0),n=16); point((-3.2,-1.3,2.6),60 if not open_ else 10,(1,.5,.15),.2)
def boat(x,y,z,c,s,rz,i,m,kind=0):
    def f():
        B=mat('hb%d'%i,c,.4,coat=.5,noise=(3,tuple(A(c)*.7)),bump=(10,.15)); 
        if kind==0: o=lathe([(0,1.6),(.30,1.3),(.58,.4),(.55,-.7),(.30,-1.25),(0,-1.3)],(0,0,0),B,n=30); o.rotation_euler=(0,math.radians(90),0); [box((-.7,q*.7,0),(.8,.6,.08),B,bev=.03) for q in(-1,1)]
        elif kind==1: lathe([(0,.62),(.5,.5),(1.05,.05),(1.0,-.15),(.4,-.42),(0,-.45)],(0,0,0),B,n=40); ring((0,0,-.02),1.05,.06,m['brass'])
        elif kind==2: box((0,0,0),(1.9,.9,.8),B,bev=.14); box((.95,0,.1),(.5,.6,.4),m['iron'],bev=.08); [tube([(q*.6,-.5,-.3),(q*.7,-.7,-.8)],.05,m['iron']) for q in(-1,1)]
        else: lathe([(0,.8),(.35,.6),(.45,0),(.35,-.6),(0,-.8)],(0,0,0),B,n=30); [tube([(0,0,.2),(math.cos(a)*1.2,math.sin(a)*1.2,-.5)],.05,B) for a in(.3,2.4,4.5)]
        lathe([(0,.1),(.16,.04),(.18,0),(0,-.05)],(.55 if kind!=3 else 0,-.45,.22),glow('pp%d'%i,(1,.75,.4),3),n=16)
    group(f,s,x,y,z); bpy.context.collection.objects[-1]; bpy.data.objects.get('g'); [setattr(o,'rotation_euler',(0,0,rz)) for o in bpy.context.collection.objects if o.name.startswith('g') and o.type=='EMPTY' and tuple(round(v,3) for v in o.location)==(round(x,3),round(y,3),round(z,3))]
BO=[(-5.1,-1.6,.55,(.55,.12,.10),.62,.3,0),(-4.2,1.6,1.1,(.14,.34,.36),.6,-.2,1),(3.9,-1.9,.35,(.60,.42,.12),.55,2.6,2),(5.2,.4,.95,(.40,.38,.44),.66,3.0,3),(3.4,2.4,1.5,(.24,.30,.14),.55,.4,1),(-2.2,3.0,2.2,(.36,.20,.40),.5,.1,0)]
def scene_halfway_rock(S,out):
    """a hut on a rock, with the lamp lit"""
    W,H=1280,800; reset(S,(W,H),True); world((.18,.10,.14),.5); bpy.context.scene.view_settings.exposure=.5; m=hut(); rockhut(m)
    for i,b in enumerate(BO[:4]): boat(*b[:3],b[3],b[4],b[5],i,m,b[6]); tube([(b[0],b[1],b[2]-.2),(b[0]*.9,b[1]-.1,-.3)],.02,m['brass'])
    area((-9,-6,9),(0,0,0),4,1700,(1,.52,.30)); area((8,5,3),(0,0,0),3,1500,(.60,.40,.9)); area((0,-10,3),(0,-1,.6),2,420,(1,.80,.60)); cam((0,-19,3.8),(0,0,.45),48); render('/tmp/work/_wr.png'); comp('/tmp/work/_wr.png',np.clip(storm_bg(W,H,51),0,255),out,.5)
def scene_halfway_morning(S,out):
    """afterwards"""
    W,H=1280,800; reset(S,(W,H),True); world((.34,.40,.56),.7); bpy.context.scene.view_settings.exposure=.45; m=hut(); rockhut(m,True)
    for i,(x,y,z,s,rz) in enumerate(((-5.4,2,2.6,.5,2.9),(-3.2,4,4.1,.4,2.5),(3.0,4,3.7,.42,.5),(5.6,1,2.3,.52,.2),(6.6,3,4.4,.34,.4))): b=BO[i]; boat(x,y,z,b[3],s,rz,i,m,b[6])
    area((9,-3,9),(0,0,0),3,2600,(1,.93,.80)); area((-8,-6,4),(0,0,0),4,700,(.60,.72,1)); cam((0,-19,3.8),(0,0,1.0),46); render('/tmp/work/_wm.png')
    b=storm_bg(W,H,52,True); yy,xx=np.mgrid[0:H,0:W]; d=np.hypot(xx-1010,yy-180); b+=(np.exp(-(d/42)**2)*255+130*np.exp(-d/90)+55*np.exp(-d/320))[...,None]*A((1,.93,.80)); comp('/tmp/work/_wm.png',np.clip(b,0,255),out,.35)
def scene_halfway_quilt(S,out):
    """one blanket"""
    W,H=1280,800; reset(S,(W,H),True); world((.10,.08,.14),.5); bpy.context.scene.view_settings.exposure=.5; m=hut(); floorw(m,(.28,.16,.09),4.2,-6,-11,11,3); stones(m,-11,11,4.2,0,8,31); box((0,4.6,4),(22,.3,9),m['dark'],bev=0); stove(-5.4,2.7,m,1.7); r=R_(4)
    bx0,bx1=-3.0,7.6; box(((bx0+bx1)/2,2.2,.45),(bx1-bx0,3.0,.9),m['wood2'],bev=.06)
    # what's under it: seven sizes of person, or thereabouts
    L=[(-2.3,1.0,.52),(-.95,.62,.34),(.35,1.25,.72),(1.65,.32,.20),(2.75,1.0,.50),(4.2,.92,.56),(5.6,.72,.42),(6.75,.95,.46)]; nx,ny=150,54; xs=np.linspace(bx0-.12,bx1+.12,nx); ys=np.linspace(-.25,2.75,ny); V=[]; C=[]
    for j,y in enumerate(ys):
        for i,x in enumerate(xs):
            z=0
            for q,l,h in L: z=max(z,h*1.25*np.exp(-((x-q)/(.44+.35*h))**2)*np.clip((y-(2.1-1.9*l))/.5,0,1)**.7)
            edge=np.clip((y+.25)/.25,0,1); z=.95+z*edge+.03*np.sin(x*3+y*2); z=z if j>1 else .45+.25*j; V.append((x+.02*np.sin(y*7),y,z)); a,b=int((x-bx0+.12)/.55),int((y+.25)/.5); c=A(PAL[(a*3+b*5+(a*b)%3)%8])*1.05; u=((x-bx0+.12)/.55)%1; v=((y+.25)/.5)%1; C.append(c*(.55 if min(u,1-u)<.05 or min(v,1-v)<.05 else 1.))
    Q=mat('qu',(.5,.5,.5),.95,attr='Col',sheen=.5,bump=(26,.5)); mesh('quilt',V,[(j*nx+i,j*nx+i+1,(j+1)*nx+i+1,(j+1)*nx+i) for j in range(ny-1) for i in range(nx-1)],Q,colors=A(C))
    # feet
    for k,(q,l,h) in enumerate(L):
        if k in(2,5): [lathe([(0,.26),(.12,.24),(.16,.08),(.13,0),(0,0)],(q+s*.2,-.42,.86),mat('ft%d'%k,PAL[(k*2+1)%8],.95,sheen=.4),n=18) for s in(-1,1)]
    for k,(q,l,h) in enumerate(L): lathe([(0,.24),(.36,.18),(.46,.02),(.3,-.06),(0,-.06)],(q,3.15,1.05),mat('pl%d'%k,(.80,.76,.70),.9),n=22)
    for k,(q,l,h) in enumerate(L): # nightcaps, hoods and scarves, and whatever's in them has its back to you
        s=.24+.34*h; c=PAL[(k*3+2)%8]; lathe([(0,s*1.25),(s*.35,s*1.15),(s*.85,s*.6),(s,0),(s*.7,-s*.6),(0,-s*.8)],(q,2.92,1.18+s*.6),mat('hd%d'%k,c,.95,sheen=.5,bump=(36,.8)),n=26); lathe([(0,s*.22),(s*.22,0),(0,-s*.22)],(q+s*.2,2.85,1.18+s*1.9),m['cream'],n=12)
    # one lamp, turned down, a pot, a line of small stockings
    tube([(-3.6,3.6,5.4),(1.,3.5,4.9),(7.4,3.6,5.5)],.025,m['cream'])
    for i in range(9): x=-2.8+i*1.15; z=5.2-.45*math.sin((x+3.6)/11*math.pi); h=(.7,.45,.9,.3,.6,.8,.35,.65,.5)[i]; c=PAL[(i*5+1)%8]; tube([(x,3.5,z),(x,3.46,z-h*.7),(x+.16*h,3.42,z-h)],.11+.07*h,mat('sk%d'%i,c,.95,sheen=.4))
    lantern(8.6,2.4,1.55,m,150); box((8.6,2.4,.75),(.9,.9,1.5),m['wood'],bev=.04); pot(-5.0,2.4,3.96,m,1.5)
    point((-5.3,-.4,1.4),420,(1,.45,.16),.4); area((-5,-5,5),(1,2,1),2.4,300,(1,.62,.34)); area((8,-3,8),(2,2,0),3,240,(.55,.55,1)); cam((1.0,-12.4,5.2),(1.0,1.6,1.95),44); render('/tmp/work/_wq.png')
    im=Image.open('/tmp/work/_wq.png').convert('RGBA'); a=np.asarray(im).astype(np.float32); al=a[...,3:]/255; Image.fromarray(np.clip(a[...,:3]*al+A((10,8,18.))*(1-al),0,255).astype(np.uint8)).save(out)
if __name__=='__main__': a=sys.argv; globals()[a[1]](int(a[2]),a[3])
