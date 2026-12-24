import sys; sys.path.insert(0,'/tmp/work/art3d')
from rooms import *
def glass(name,tint,edge=(.75,.95,1),gl=.35):
    m=bpy.data.materials.new(name); m.use_nodes=True; nt=m.node_tree; nt.nodes.clear(); N=nt.nodes.new; L=nt.links.new
    o=N('ShaderNodeOutputMaterial'); mx=N('ShaderNodeMixShader'); t=N('ShaderNodeBsdfTransparent'); g=N('ShaderNodeBsdfGlossy'); lw=N('ShaderNodeLayerWeight'); r=N('ShaderNodeMapRange')
    t.inputs[0].default_value=(*tint,1); g.inputs[0].default_value=(*edge,1); g.inputs['Roughness'].default_value=.08; lw.inputs[0].default_value=.35
    r.inputs[3].default_value=.05; r.inputs[4].default_value=gl+.35; L(lw.outputs['Facing'],r.inputs[0]); L(r.outputs[0],mx.inputs[0]); L(t.outputs[0],mx.inputs[1]); L(g.outputs[0],mx.inputs[2]); L(mx.outputs[0],o.inputs[0]); return m
def ring(c,r,w,m,tilt=0,sq=1):
    tube([(c[0]+r*np.cos(a),c[1]+r*sq*np.sin(a),c[2]+tilt*np.sin(a)) for a in np.linspace(0,2*np.pi,64)],w,m)
HP={ # suit, trim, skin a, skin b, iris, accent
 'muro':((.02,.17,.20),(.75,.50,.20),(.72,.20,.12),(.95,.55,.30),(.95,.72,.20),(.75,.60,.35)),
 'ansa':((.42,.15,.06),(.70,.46,.18),(.34,.18,.48),(.70,.45,.75),(.55,.85,.45),(.85,.55,.12)),
 'teck':((.055,.055,.075),(.80,.74,.62),(.78,.66,.34),(.96,.90,.66),(.85,.30,.12),(.85,.83,.76)),
 'lio':((.09,.20,.38),(.75,.55,.26),(.12,.45,.42),(.45,.80,.62),(.95,.62,.25),(.80,.32,.18))}
def hadal(who,step=0):
    suit,trim,sa,sb,iris,acc=HP[who]; M=mat('suit',suit,.38,coat=.45,noise=(3,tuple(np.array(suit)*.6)),bump=(18,.15)); B=mat('brass',trim,.28,metal=1,bump=(30,.12)); D=mat('rub',(.05,.045,.05),.7,bump=(30,.4)); A2=mat('acc',acc,.5,coat=.3)
    # the head: soft mantle, wide-set eyes, a short curtain of arms
    sk=mat('skin',tuple(np.array(sa)**1.5),.42,sss=.12,coat=.25,noise=(5.5,tuple(np.array(sb)**1.6)),bump=(26,.3))
    f=F((-.7,-.7,-.7),(.7,.7,.8),110); f.add(f.ell((0,.10,.20),(.33,.36,.36)),.02); f.add(f.ell((0,-.06,-.08),(.34,.27,.20)),.16)
    for s in(-1,1): f.add(f.ell((s*.27,-.17,.0),(.15,.14,.14)),.07); f.add(f.ell((s*.33,.16,.22),(.13,.05,.22)),.05)
    f.mesh('head',sk)
    ew=mat('ew',(.93,.90,.80),.12,coat=1); ei=mat('ei',iris,.15,coat=1,noise=(14,tuple(np.array(iris)*.55))); ep=mat('ep',(.01,.01,.015),.05,coat=1)
    for s in(-1,1):
        c=np.array((s*.285,-.255,.01)); lathe([(0,.085),(.05,.07),(.08,.03),(.088,0),(.08,-.03),(.05,-.07),(0,-.085)],c,ei,n=28)
        for x in(-1,0,1): lathe([(0,.026),(.022,.012),(.026,0),(.022,-.012),(0,-.026)],c+np.array((x*.032,-.077+.008*abs(x),-.012*(abs(x)))),ep,n=12)
        o=[(c[0]+.10*np.cos(a),c[1]-.02-.05*np.sin(a),c[2]+.075*np.sin(a)+.018) for a in np.linspace(.15,np.pi-.15,20)]; tube(o,.030,sk)
    for i in range(7):
        x=(i-3)*.085; t=np.linspace(0,1,16); tube([(x*(1+.5*q)+.03*np.sin(q*5+i),-.25-.07*np.sin(q*3+i*.7),-.17-.34*q) for q in t],.036*1.0,sk)
    # helmet, full of water
    prof=[(.62*np.sin(a),.62*np.cos(a)*1.02) for a in np.linspace(0.001,2.28,36)]; lathe(prof,(0,.02,.06),glass('dome',(.80,.95,.97)),n=72)
    for z,r,w in((-.36,.50,.075),(-.45,.56,.06)): ring((0,.02,z),r,w,B)
    for a in np.linspace(0,2*np.pi,13)[:-1]: lathe([(0,.05),(.035,.03),(.04,0)],(.56*np.cos(a),.02+.56*np.sin(a),-.41),B,n=8)
    tube([(0,.02+.64*np.sin(a),.06+.64*np.cos(a)) for a in np.linspace(.35,2.2,24)],.03,B)
    rr=np.random.default_rng(3)
    for _ in range(12): lathe([(0,.016),(.016,0),(0,-.016)],(rr.uniform(-.3,.3),-.36+rr.uniform(-.05,.1),rr.uniform(.1,.5)),mat('bub',(.9,1,1),.05,emit=.5),n=10,scale=rr.uniform(.4,1.2))
    # barrel body
    lathe([(0,-.42),(.48,-.44),(.66,-.62),(.72,-.95),(.70,-1.35),(.60,-1.70),(.52,-1.82),(0,-1.86)],(0,.05,0),M,n=64)
    for z,r in((-.70,.70),(-1.38,.71),(-1.76,.57)): ring((0,.05,z),r,.045,B)
    lathe([(0,0),(.15,0),(.17,.04),(.13,.05),(0,.05)],(0,0,0),B,n=30).rotation_euler=(math.radians(90),0,0); g=bpy.context.collection.objects[-1]; g.location=(.0,-.66,-.98)
    q=lathe([(0,.055),(.12,.052)],(0,0,0),mat('dial',(.9,.85,.7),.3,emit=.5),n=24); q.rotation_euler=(math.radians(90),0,0); q.location=(0,-.66,-.98); tube([(0,-.725,-.98),(.06,-.725,-.92)],.012,D)
    if who=='teck': # one side of everything
        o=lathe([(.49,-.45),(.672,-.62),(.732,-.95),(.712,-1.35),(.612,-1.70)],(0,.05,0),A2,n=64); me=o.data; import bmesh; bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.x<-.01],context='VERTS'); bm.to_mesh(me); bm.free()
    if who=='muro':
        for k in(0,.09): tube([(-.60+1.2*t,-.50-.20*np.sin(t*np.pi),-.62-.85*t-k) for t in np.linspace(0,1,30)],.055,A2)
    if who=='ansa':
        box((0,-.60,-1.55),(.7,.12,.30),A2); 
        for x in(-.22,0,.22): tube([(x,-.70,-1.62),(x,-.70,-1.28)],.03,B)
    if who=='lio':
        t=np.linspace(0,2*np.pi,50); tube([(.60*np.cos(a),.02+.60*np.sin(a),-.52-.05*np.sin(a*2)) for a in t],.095,A2); tube([(.28+.04*np.sin(q*4),-.62-.03*q,-.55-.55*q) for q in np.linspace(0,1,14)],.085,A2)
    # four arms, bellows to the wrist
    def arm(p,hand):
        p=np.array(p); t=np.linspace(0,1,34); q=((1-t)**2)[:,None]*p[0]+(2*t*(1-t))[:,None]*p[1]+(t**2)[:,None]*p[2]; tube(q.tolist(),.115,D)
        for k in range(2,32,3): d=nrm(q[k+1]-q[k-1]); u=nrm(np.cross(d,(0,1,.3))); v=np.cross(d,u); tube([(q[k]+.128*(u*np.cos(a)+v*np.sin(a))).tolist() for a in np.linspace(0,2*np.pi,18)],.026,M)
        e=q[-1]; lathe([(0,.10),(.13,.08),(.15,0),(.13,-.08),(0,-.10)],e,B,n=24)
        for a in(-.6,0,.6): tube([(e+np.array((.10*np.sin(a)*1.1,-.04,-.05))).tolist(),(e+np.array((.17*np.sin(a),-.12,-.17))).tolist(),(e+np.array((.10*np.sin(a),-.19,-.26))).tolist()],.036,sk if hand else B)
    sw=.18 if step else 0
    for s in(-1,1):
        arm([(s*.62,.05,-.72),(s*1.02,-.05,-1.0),(s*.80,-.42-s*sw,-1.42)],0); arm([(s*.60,-.10,-1.05),(s*.80,-.55,-1.35),(s*.36,-.80,-1.30-.05*s)],1)
    for s in(-1,1):
        y=(s*.36 if step else 0); l=.12 if step and s<0 else 0
        tube([(s*.27,.05,-1.72),(s*.29,y*.5,-2.25),(s*.29,y,-2.66+l)],.17,D)
        for z in(-1.98,-2.22,-2.46): k=(-1.72-z)/.94; ring((s*(.27+.02*k),y*k,z+l*k),.185,.03,M)
        lathe([(0,-2.55),(.21,-2.55),(.27,-2.72),(.31,-2.92),(0,-2.92)],(s*.29,y-.05,l),M,n=28); ring((s*.29,y-.05,-2.86+l),.31,.04,B)
def robot(who,step=0):
    B=mat('brass',(.72,.48,.20),.30,metal=1,bump=(30,.12)); D=mat('rub',(.05,.045,.05),.7,bump=(30,.4)); S_=mat('steel',(.50,.52,.56),.35,metal=1,bump=(24,.25))
    glow=lambda c,e=5: mat('glow',c,.3,emit=e,emitcol=c)
    def limb(pts,r,m,hand=None):
        tube(pts,r,m); 
        for p in pts[1:-1]: lathe([(0,r*1.5),(r*1.35,r*.9),(r*1.6,0),(r*1.35,-r*.9),(0,-r*1.5)],p,B,n=20)
        if hand:
            e=np.array(pts[-1]); lathe([(0,.09),(.10,.07),(.12,0),(.10,-.07),(0,-.09)],e,B,n=20)
            for a in(-.7,0,.7): tube([(e+np.array((.10*np.sin(a),-.05,-.05))).tolist(),(e+np.array((.13*np.sin(a),-.12,-.18))).tolist()],.032,S_)
    k=.20 if step else 0
    if who=='gerald': # once a lift: gates, a floor dial, a very upright manner
        R=mat('lac',(.40,.045,.04),.28,coat=.8,noise=(3,(.26,.03,.03))); C=mat('cream',(.82,.72,.52),.4,coat=.4)
        box((0,.05,-1.25),(1.05,.70,1.75),R,bev=.10); box((0,-.31,-1.22),(.80,.06,1.40),D,bev=.04)
        for i in range(7): x=-.33+i*.11; tube([(x,-.36,-1.90),(x,-.36,-.56)],.016,B)
        for r_ in range(4):
            for i in range(6): x=-.33+i*.11; z=-1.85+r_*.32; tube([(x,-.375,z),(x+.11,-.375,z+.32)],.011,B); tube([(x+.11,-.375,z),(x,-.375,z+.32)],.011,B)
        for z in(-.36,-2.10): box((0,.05,z),(1.15,.80,.09),B,bev=.03)
        tube([(0,.05,-.35),(0,.05,-.12)],.10,B)
        o=lathe([(0,.16),(.46,.16),(.52,.08),(.52,-.12),(.44,-.18),(0,-.18)],(0,0,0),R,n=56); o.rotation_euler=(math.radians(90),0,0); o.location=(0,.02,.22)
        o=lathe([(0,0),(.41,0)],(0,0,0),mat('face',(.95,.88,.68),.3,emit=.9,emitcol=(1,.82,.5)),n=48); o.rotation_euler=(math.radians(90),0,0); o.location=(0,-.155,.22); tube([(.45*np.cos(a),-.15,.22+.45*np.sin(a)) for a in np.linspace(0,2*np.pi,50)],.035,B)
        for a in np.linspace(.35,np.pi-.35,7): tube([(.31*np.cos(a),-.17,.13+.31*np.sin(a)),(.36*np.cos(a),-.17,.13+.36*np.sin(a))],.014,D)
        tube([(0,-.185,.13),(.20,-.185,.36)],.017,mat('hand',(.6,.05,.03),.4)); lathe([(0,.04),(.04,0),(0,-.04)],(0,-.18,.13),B,n=16)
        for s in(-1,1): lathe([(0,.055),(.045,.03),(.055,0),(.045,-.03),(0,-.055)],(s*.155,-.17,.06),D,n=20)
        tube([(.10*np.cos(a),-.175,-.03-.035*np.sin(a)) for a in np.linspace(0,np.pi,12)],.012,D)
        lathe([(.33,.66),(.33,.80),(.35,.80),(.35,.84),(0,.84)],(0,.02,-.05),R,n=40); ring((0,.02,.63),.345,.03,B)
        for s in(-1,1):
            limb([(s*.55,.05,-.62),(s*.80,.0+s*k*.6,-1.10),(s*.72,-.25+s*k,-1.55)],.065,S_,1)
            y=s*k*1.6; limb([(s*.27,.05,-2.10),(s*.28,y*.4-.04,-2.45),(s*.28,y,-2.75)],.075,S_); box((s*.28,y-.07,-2.85),(.30,.50,.14),R,bev=.05)
    if who=='mag': # a loader with a very small head
        Y_=mat('yel',(.74,.42,.05),.42,coat=.3,noise=(2.2,(.45,.22,.05)),bump=(10,.4)); 
        box((0,.10,-.85),(1.75,.95,1.10),Y_,bev=.16); box((0,.10,-1.52),(1.05,.75,.45),D,bev=.10); box((0,-.40,-.85),(1.0,.08,.62),S_,bev=.04)
        for i in range(5): box((0,-.45,-1.08+i*.115),(.86,.04,.045),D,bev=.01)
        for s in(-1,1): 
            for q in range(3): box((s*.72,-.385,-1.28+q*.15),(.22,.03,.07),D,.0,bev=.0)
        tube([(0,-.02,-.32),(0,-.06,-.12)],.09,S_); box((0,-.08,.06),(.52,.40,.34),Y_,bev=.09)
        for s in(-1,1): o=lathe([(0,.06),(.085,.05),(.095,-.05),(0,-.06)],(0,0,0),B,n=24); o.rotation_euler=(math.radians(90),0,0); o.location=(s*.125,-.29,.08); o=lathe([(0,0),(.072,0)],(0,0,0),glow((1,.80,.42),6),n=24); o.rotation_euler=(math.radians(90),0,0); o.location=(s*.125,-.352,.08)
        # a paper flower, tucked in
        pt=mat('pet',(.85,.22,.36),.7)
        for a in np.linspace(0,2*np.pi,7)[:-1]: lathe([(0,.075),(.055,.04),(.075,0),(.055,-.04),(0,-.075)],(.27+.105*np.cos(a),-.18,.29+.105*np.sin(a)),pt,n=14)
        lathe([(0,.04),(.04,0),(0,-.04)],(.27,-.24,.29),mat('pc',(1,.8,.2),.5),n=12,scale=1.5)
        for s in(-1,1):
            limb([(s*.92,.10,-.62),(s*1.22,-.02+s*k,-1.25),(s*1.05,-.42+s*k,-1.80)],.15,S_); lathe([(0,.24),(.22,.20),(.28,0),(.22,-.20),(0,-.24)],(s*.95,.10,-.55),Y_,n=32); box((s*1.05,-.46+s*k,-1.98),(.44,.42,.34),Y_,bev=.08)
            for q in(-.13,.13): box((s*1.05+q,-.58+s*k,-2.24),(.13,.16,.30),S_,bev=.04)
            y=s*k*1.4; limb([(s*.36,.10,-1.70),(s*.42,y*.4,-2.12),(s*.42,y,-2.55)],.15,S_); box((s*.42,y-.08,-2.76),(.52,.78,.32),Y_,bev=.09)
    if who=='lunch': # once a vending machine
        T=mat('teal',(.05,.36,.36),.35,coat=.5,noise=(3,(.03,.24,.26))); box((0,.05,-1.0),(1.20,.80,2.05),T,bev=.12); box((-.10,-.34,-.98),(.80,.08,1.20),mat('in',(.95,.85,.62),.5,emit=1.1,emitcol=(1,.80,.50)),bev=.02)
        cs=[(.80,.18,.12),(.95,.65,.15),(.20,.45,.70),(.35,.60,.25),(.70,.30,.55)]; r=np.random.default_rng(5)
        for q in range(4):
            box((-.10,-.42,-1.50+q*.29),(.80,.12,.025),B,bev=0)
            for i in range(5):
                if q==1 and i==2: continue
                c=cs[r.integers(0,5)]; box((-.41+i*.155,-.43,-1.39+q*.29),(.10,.08,.18),mat('sn',c,.4,coat=.4),bev=.02)
        o=box((-.10,-.50,-.98),(.84,.02,1.24),glass('gl',(.95,1,1),gl=.12),bev=0); 
        for a,b in(((-.53,-.36),(.33,-.36)),((-.53,-1.60),(.33,-1.60)),((-.53,-.36),(-.53,-1.60)),((.33,-.36),(.33,-1.60))): tube([(a[0],-.50,a[1]),(b[0],-.50,b[1])],.028,B)
        box((-.10,-.38,-1.80),(.66,.08,.20),D,bev=.03)
        for i in range(6): lathe([(0,.03),(.035,.02),(.04,0)],(.42+.10*(i%2),-.38,-.72-.12*(i//2)),B,n=12)
        # the face lives in the sign
        box((0,-.02,.24),(1.05,.62,.44),mat('sign',(.95,.86,.62),.4,emit=.9,emitcol=(1,.86,.55)),bev=.10); 
        for a in((-.55,.02),(.55,.02),(-.55,.46),(.55,.46)): pass
        for z in(.03,.46): box((0,-.02,z),(1.10,.68,.05),B,bev=.02)
        for s in(-1,1): lathe([(0,.085),(.06,.06),(.075,0),(.06,-.06),(0,-.085)],(s*.20,-.33,.27),D,n=20); lathe([(0,.02),(.02,0),(0,-.02)],(s*.20+.02,-.40,.31),glow((1,1,1),4),n=10); lathe([(0,.03),(.06,0),(0,-.03)],(s*.34,-.33,.17),mat('chk',(.95,.45,.35),.6),n=16)
        tube([(.09*np.cos(a),-.345,.17-.045*np.sin(a)) for a in np.linspace(0,np.pi,12)],.014,D)
        for s in(-1,1):
            limb([(s*.62,.05,-.75),(s*.88,-.10+s*k*.6,-1.15),(s*.72,-.45+s*k,-1.35)],.06,S_,1); y=s*k*1.6; limb([(s*.32,.05,-2.0),(s*.33,y*.4-.03,-2.38),(s*.33,y,-2.72)],.08,S_); box((s*.33,y-.07,-2.84),(.34,.52,.15),B,bev=.05)
def wick(step=0):
    z0=-.28+(.10 if step else 0); G=glass('ves',(.90,.95,1),(.8,.9,1),.5)
    pr=[(0,.86),(.10,.82),(.16,.70),(.30,.52),(.50,.20),(.56,-.10),(.46,-.42),(.26,-.66),(.10,-.92),(.0,-1.18)]
    t=np.linspace(0,1,60); pr=[(float(np.interp(q,np.linspace(0,1,10),[p[0] for p in pr])),float(np.interp(q,np.linspace(0,1,10),[p[1] for p in pr]))) for q in t]
    for _ in range(4): pr=[pr[0]]+[((pr[i-1][0]+2*pr[i][0]+pr[i+1][0])/4,(pr[i-1][1]+2*pr[i][1]+pr[i+1][1])/4) for i in range(1,59)]+[pr[-1]]
    lathe(pr,(0,0,z0),G,n=80)
    core=mat('core',(1,.86,.55),.3,emit=16,emitcol=(1,.80,.45)); cool=mat('cool',(.55,.75,1),.3,emit=5,emitcol=(.45,.70,1)); 
    q=np.linspace(0,1,140); tube([(.30*np.sin(np.pi*a)*np.cos(a*15+step),.30*np.sin(np.pi*a)*np.sin(a*15+step),z0-.55+1.05*a) for a in q],.016,core)
    tube([(.20*np.sin(np.pi*a)*np.cos(-a*11),.20*np.sin(np.pi*a)*np.sin(-a*11),z0-.40+.85*a) for a in q],.010,cool)
    lathe([(0,.15),(.09,.07),(.11,0),(.09,-.07),(0,-.15)],(0,0,z0-.02),core,n=24)
    # loose rings of small lights that keep their own time
    r=np.random.default_rng(6)
    for rad,tl,n,c in((.86,.22,26,cool),(1.05,-.30,34,core)):
        for a in np.linspace(0,2*np.pi,n)[:-1]:
            a=a+step*.12; lathe([(0,.022),(.020,0),(0,-.022)],(rad*np.cos(a),rad*np.sin(a),z0+tl*np.sin(a+.6)),c,n=8,scale=r.uniform(.5,1.25))
    point((0,0,z0),60,(1,.80,.5),.15)
def build(who,step=0):
    if who in HP: hadal(who,step)
    elif who=='wick': wick(step)
    else: robot(who,step)
def backdrop(im,out):
    from PIL import Image
    im=im.convert('RGBA').transpose(Image.FLIP_LEFT_RIGHT); W=im.width; x=np.linspace(0,1,W)[None,:,None]; y=np.linspace(0,1,W)[:,None,None]
    bg=(np.array([20,26,62])*(1-x)+np.array([62,28,92])*x)*(1.12-.45*y); n=gaussian_filter(np.random.default_rng(3).normal(0,1,(W,W)),W/26); bg=bg*(1+.05*n/n.std())[...,None]
    B=Image.fromarray(np.clip(bg,0,255).astype(np.uint8)).convert('RGBA'); 
    if 'wick' in out: a=np.asarray(im).astype(float); g=gaussian_filter(a[...,:3]*(a[...,3:]/255),(W/18,W/18,0)); B=Image.fromarray(np.clip(np.asarray(B)[...,:3]+g*1.3,0,255).astype(np.uint8)).convert('RGBA')
    B.alpha_composite(im); B.convert('RGB').save(out.replace('.png','.jpg'),quality=95)
def portrait(who,out,S,px):
    from PIL import Image
    reset(S,(px,px),True,threads=2); world((.10,.10,.24),.5); build(who); bpy.context.scene.view_settings.exposure=.5
    C={'gerald':((1.6,-6.4,.35),(0,0,-.12),86),'mag':((1.9,-7.4,.35),(0,0,-.52),82),'lunch':((1.7,-7.0,.2),(0,0,-.38),84),'wick':((.8,-7,.1),(0,0,-.35),98)}.get(who,((1.7,-6.0,.05),(0,0,-.36),96)); cam(*C)
    area((-3,-4,3.0),(0,0,-.2),1.1,480,(1,.82,.60)); area((3.4,1.6,1.6),(0,0,-.1),1.2,380,(.70,.45,1)); area((2.6,-4,.5),(0,0,-.2),2.5,150,(.9,.75,.85)); render(out); backdrop(Image.open(out),out)
def sheet(who,out,H,S=14,px=256):
    from PIL import Image
    cells={}
    for step in(0,1):
        reset(S,(px,px),True,threads=2); world((.35,.36,.45),.75); build(who,step); E_=bpy.data.objects.new('root',None); bpy.context.collection.objects.link(E_)
        for o in list(bpy.context.collection.objects):
            if o is not E_ and o.parent is None: o.parent=E_
        top={'gerald':.86,'mag':.42,'lunch':.52,'wick':.70}.get(who,.74); bot=-2.95; c=(top+bot)/2; h=top-bot
        cam((0,-12,c+3.1),(0,0,c),50,ortho=h*96/H); area((-4,-6,6),(0,0,-1),2.5,1250,(1,.90,.76)); area((5,3,3),(0,0,-1),2,500,(.62,.60,1)); area((3,-6,0),(0,0,-1),4,250,(.8,.85,1))
        for i,a in enumerate((0,-90,90,180)): E_.rotation_euler=(0,0,math.radians(a)); p=f'/tmp/work/c_{who}_{step}_{i}.png'; render(p); cells[step,i]=Image.open(p).convert('RGBA')
    W=Image.new('RGBA',(384,192))
    for (r,c_),im in cells.items():
        im=im.resize((96,96),Image.LANCZOS); a=np.array(im); a[a[...,3]<14]=0; im=Image.fromarray(a); b=im.getbbox(); f=Image.new('RGBA',(96,96)); f.paste(im,(0,(92-b[3]) if who!='wick' else (80-b[3] if r==0 else 77-b[3]))); W.paste(f,(c_*96,r*96))
    W.save(out); print(out,W.getbbox())
if __name__=='__main__':
    if sys.argv[1]=='p': portrait(sys.argv[2],sys.argv[3],int(sys.argv[4]),int(sys.argv[5]))
    else: sheet(sys.argv[2],sys.argv[3],int(sys.argv[4]))
