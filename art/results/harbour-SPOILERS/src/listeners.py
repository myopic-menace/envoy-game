import sys; sys.path.insert(0,'/tmp/work/art3d')
from town import *
import crew
A=np.array
# People with no eyes and very large ears. They have never seen anything, themselves included.
P={
 'tuned':dict(fur=(.17,.18,.27),pale=(.88,.86,.84),ear=(.42,.17,.22),nose=(.10,.08,.10),s=1.0),
 'meanwhile':dict(fur=(.42,.17,.07),pale=(.95,.82,.64),ear=(.60,.22,.17),nose=(.16,.07,.06),s=1.0),
 'asyou':dict(fur=(.13,.07,.07),pale=(.78,.62,.50),ear=(.40,.12,.11),nose=(.05,.03,.04),s=1.0),
 'crackle':dict(fur=(.62,.40,.16),pale=(.98,.92,.78),ear=(.80,.32,.24),nose=(.20,.09,.08),s=.72)}
def ear(s,pal,hm,child,up=1.):
    """a dish of an ear: cupped forward, ridged inside, furred behind"""
    L=1.06*up; nu,nv=61,46; u=np.linspace(-1,1,nu); v=np.linspace(0,1,nv); U,V=np.meshgrid(u,v)
    w=.50*np.sin(np.clip(V*1.02+.05,0,1)*np.pi)**.62*(1.05-.22*V)+.05
    x=U*w; z=V*L; y=.34*(U**2)*-1*(w/.5)+.10*np.cos(V*np.pi)*0+.07*np.sin(V*np.pi*9)*(1-U**2)*.35+.16*(1-np.sin(V*np.pi))
    Q=np.stack([x,y,z],-1).reshape(-1,3); t=s*.40; ct,st=math.cos(t),math.sin(t); Q=Q@A([[ct,-st,0],[st,ct,0],[0,0,1]]).T  # turned out a little
    b=s*(.62 if not child else .72); cb,sb=math.cos(b),math.sin(b); Q=Q@A([[cb,0,sb],[0,1,0],[-sb,0,cb]]).T+A([s*.27,.02,.36])  # and leaning apart
    idx=[(j*nu+i,j*nu+i+1,(j+1)*nu+i+1,(j+1)*nu+i) for j in range(nv-1) for i in range(nu-1)]
    g=np.clip(1-(U**2)*.9,0,1)*np.clip(1.15-V*.7,0,1); col=(A(pal['ear'])[None,None]*(.55+.6*g[...,None])+A(pal['pale'])[None,None]*.10*np.sin(V*np.pi*18)[...,None]*(1-U[...,None]**2)).reshape(-1,3)
    m=mat('ear',(1,1,1),.55,sss=.35,attr='Col',bump=(24,.25)); o=mesh('ear',Q,idx,m,colors=np.clip(col,.01,1)); md=o.modifiers.new('s','SOLIDIFY'); md.thickness=.045; md.offset=0
    G=Q.reshape(nv,nu,3); n=5200 if not child else 4200; r=np.random.default_rng(3+s); i=r.uniform(0,nu-1.01,n); j=r.uniform(0,nv-1.01,n); q=G[j.astype(int),i.astype(int)]+r.normal(0,.008,(n,3))
    back=nrm(A([0,1,0])[None]*1+r.normal(0,.35,(n,3))+A([0,0,.6])); t=np.linspace(0,1,5); q=q+A([0,.03,0]); PP=q[:,None]+back[:,None]*(t[None,:,None]*r.uniform(.05,.10,n)[:,None,None]); strands('ef',PP,.0055*(1-t)**.6+.0006,np.tile(A(pal['fur']),(n,1))*r.uniform(.7,1.2,(n,1)),hm)
    # a rim of longer hair
    rim=np.concatenate([G[4:,0],G[-1],G[4:,-1][::-1]]); n=2600; k=r.integers(0,len(rim),n); c0=G.reshape(-1,3).mean(0); d=nrm(nrm(rim[k]-c0)+r.normal(0,.22,(n,3))); PP=rim[k][:,None]+d[:,None]*(t[None,:,None]*r.uniform(.05,.13,n)[:,None,None]); strands('er',PP,.006*(1-t)**.6+.0006,np.tile(A(pal['fur'])*.6+A(pal['pale'])*.4,(n,1))*r.uniform(.7,1.15,(n,1)),hm)
    # tufts from inside, where they'd be on a cat
    n=420; k0=r.uniform(.05,.30,n); u0=r.uniform(-.8,.8,n); q=G[(k0*(nv-1)).astype(int),((u0+1)/2*(nu-1)).astype(int)]; d=nrm(A([0,-.7,.75])[None]+r.normal(0,.25,(n,3))+A([s*.2,0,0])); PP=q[:,None]+d[:,None]*(t[None,:,None]*r.uniform(.15,.34,n)[:,None,None]); strands('et',PP,.0055*(1-t)**.6+.0006,np.tile(A(pal['pale']),(n,1))*r.uniform(.8,1.1,(n,1)),hm)
def head(pal,child=False,elder=False,smile=1.,up=1.):
    f=F((-1,-1.05,-1.0),(1,1,1),90)
    f.add(f.ell((0,.05,.08),(.58,.56,.52))); f.add(f.ell((0,-.27,-.10),(.40,.36,.33)),.18); f.add(f.ell((0,-.52,-.20),(.17,.19,.13)),.14)
    f.add(f.ell((.28,-.24,-.22),(.21,.2,.18)),.12); f.add(f.ell((-.28,-.24,-.22),(.21,.2,.18)),.12); f.add(f.cap((0,.12,-.35),(0,.14,-1.0),.27,.33),.15)
    for s in(-1,1): f.add(f.ell((s*.24,-.44,.13),(.15,.10,.07)),.10)  # a brow, and nothing under it
    skin=mat('skin',A(pal['fur'])*.6,.8); h=f.mesh('head',skin); hm=hair_mat()
    nose=mat('nose',pal['nose'],.30,sss=.2,coat=.5); g=F((-.16,-.92,-.30),(.16,-.58,.0),40); g.add(g.ell((0,-.735,-.125),(.085,.055,.050)),.02); g.mesh('nose',nose)
    mouth=lambda Q: np.abs(Q[:,2]+.300-smile*1.15*np.abs(Q[:,0])**1.5)+10*np.maximum(0,np.abs(Q[:,0])-.21)+3*np.maximum(0,Q[:,1]+.42)
    lid=lambda Q: np.minimum(*[np.abs(Q[:,2]-.055+.55*(Q[:,0]-s*.235)**2*3)+8*np.maximum(0,np.abs(Q[:,0]-s*.235)-.105)+3*np.maximum(0,Q[:,1]+.30) for s in(-1,1)])
    def length(Q):
        front=np.clip((Q[:,1]+.62)/.75,0,1); L=.050+.15*front+.07*np.clip(Q[:,2]-.2,0,1); L=np.where(np.linalg.norm((Q-A([0,-.735,-.125]))/A([1,1,.8]),axis=1)<.085,0,L); L=np.where(mouth(Q)<.022,0,L)
        L=np.where(lid(Q)<.016,.004,L); return L+.15*np.clip((-.2-Q[:,2])/.4,0,1)*np.clip((Q[:,1]+.45)/.4,0,1)
    def flow(Q,N): d=nrm(Q-A([0,-.74,-.12])); d[:,1]+=.35; d[:,2]+=.12*np.sign(Q[:,2]+.1); return d
    def cols(Q):
        base=A(pal['fur'])[None]*np.ones((len(Q),1))
        def mx(b,c,t): t=np.clip(t,0,1)[:,None]; return b*(1-t)+A(c)*t
        base=mx(base,pal['pale'],1.35-np.linalg.norm((Q-A([0,-.62,-.18]))/A([.46,.44,.30]),axis=1)); base=mx(base,pal['pale'],.9-np.abs(Q[:,0])/.07); base=mx(base,pal['ear'],(1.-np.linalg.norm((np.abs(Q)*A([1,0,0])+Q*A([0,1,1])-A([.34,-.42,-.16]))/A([.13,.14,.09]),axis=1))*.7); 
        base=mx(base,A(pal['fur'])*.25,(.034-lid(Q))/.016)
        if elder: base=mx(base,pal['pale'],np.clip((Q[:,2]-.35)*2,0,.6))
        return base
    fur(h,120000 if not child else 110000,length,flow,cols,hm,lift=.2,rad=.0040,clump=.36,droop=.08,jit=.14)
    dk=mat('ink',A(pal['fur'])*.12,.6)
    for s in(-1,1): tube([(s*.235+x,-.535+.35*(x*s+.0)**2*2+.10*abs(x),.052-1.65*x*x) for x in np.linspace(-.105,.105,12)],.011,dk) # eyes that never opened: a line, gently down
    for s in(-1,1): ear(s,pal,hm,child,up)
    # whiskers
    n=14; r=np.random.default_rng(5); s=np.where(np.arange(n)%2,1,-1); p=np.stack([s*.12,np.full(n,-.66),-.20+r.normal(0,.03,n)],-1); d=nrm(np.stack([s*1.,np.full(n,-.25),r.uniform(-.25,.35,n)],-1)); t=np.linspace(0,1,7); Q=p[:,None]+d[:,None]*(t[None,:,None]*r.uniform(.30,.46,n)[:,None,None]); Q[...,2]-=.10*t**2; strands('wh',Q,.0042*(1-t)**.6+.0008,np.tile(A((.95,.92,.88)),(n,1)),hm)
    return h,hm
def coat(who,step,hm):
    k=.20 if step else 0; pal=P[who]; B=mat('brass',(.72,.48,.20),.30,metal=1,bump=(30,.12)); D=mat('blk',(.03,.03,.045),.75,bump=(50,.4),sheen=.4); W=mat('sh',(.90,.87,.80),.7,bump=(60,.2))
    C={'tuned':(.035,.035,.055),'meanwhile':(.03,.17,.09),'asyou':(.17,.09,.045),'crackle':(.80,.38,.015)}[who]; m=mat('coat',C,.85 if who!='crackle' else .30,bump=(46,.5) if who!='crackle' else (8,.25),sheen=.35 if who!='crackle' else 0,coat=.0 if who!='crackle' else .7,noise=(6,tuple(A(C)*.72)))
    lathe([(0,-.62),(.30,-.62),(.46,-.80),(.56,-1.15),(.64,-1.6),(.68,-2.0),(.66,-2.12),(0,-2.08)] if who!='meanwhile' else [(0,-.62),(.30,-.62),(.46,-.80),(.56,-1.15),(.70,-1.7),(.86,-2.35),(.84,-2.45),(0,-2.4)],(0,.06,0),m,n=60)
    if who=='tuned': # he is dressed for the evening
        v=[(-.24,-.44,-.78),(.24,-.44,-.78),(.16,-.60,-1.35),(0,-.64,-1.55),(-.16,-.60,-1.35)]; mesh('sf',v,[[0,1,2,3,4]],W,smooth=False).location.y=-.0
        o=lathe([(0,.36),(.30,.34),(.34,-.1),(.10,-.46),(0,-.5)],(0,0,0),W,n=30); o.scale=(.62,.30,1); o.location=(0,-.36,-1.08)
        for s in(-1,1): o=lathe([(0,.17),(.10,.15),(.05,0),(0,0)],(0,0,0),D,n=20); o.rotation_euler=(0,math.radians(90)*s,0); o.location=(s*.02,-.56,-.76); tube([(s*.18,-.42,-.72),(s*.30,-.52,-1.05),(s*.10,-.60,-1.62)],.05,mat('sat',(.05,.05,.08),.25,coat=.6))
        lathe([(0,.05),(.05,0),(0,-.05)],(0,-.60,-.76),D,n=14)
        for z in(-1.02,-1.22): lathe([(0,.03),(.03,0),(0,-.03)],(0,-.60 if z<-1.1 else -.57,z),B,n=12)
        lathe([(0,.07),(.03,.06),(.09,.03),(.07,0),(.09,-.03),(.03,-.06),(0,-.07)],(-.36,-.44,-1.0),mat('car',(.75,.08,.08),.6),n=14)
    if who=='meanwhile': # an apron, over the best cardigan, and a scarf that was described to her
        o=lathe([(0,.55),(.26,.5),(.50,-.1),(.62,-.70),(.60,-.78),(0,-.74)],(0,0,0),mat('ap',(.93,.88,.74),.8,bump=(60,.3)),n=30); o.scale=(.92,.34,1); o.location=(0,-.44,-1.5)
        for i in range(9): a=i*2.3; lathe([(0,.02),(.035,0),(0,-.02)],(.40*math.sin(a),-.66-.02*(i%3),-1.55-.055*i),mat('dt%d'%(i%2),((.80,.16,.14),(.16,.34,.60))[i%2],.6),n=12)
        for q in range(3): tube([((.42-.03*q)*np.cos(a),.03+(.36-.02*q)*np.sin(a),-.70-.075*q+.03*np.sin(a*3+q)) for a in np.linspace(0,2*np.pi,50)],.062,mat('sc%d'%q,((.72,.14,.16),(.82,.30,.20),(.72,.14,.16))[q],.9,bump=(70,.6),sheen=.4))
    if who=='asyou': # the Doctor: a waistcoat, a watch-chain and a thing for listening with
        o=lathe([(0,.5),(.28,.46),(.42,0),(.40,-.55),(0,-.6)],(0,0,0),mat('wc',(.42,.10,.10),.8,bump=(60,.5),noise=(20,(.30,.06,.07))),n=30); o.scale=(.95,.42,1); o.location=(0,-.33,-1.25)
        for i in range(4): lathe([(0,.035),(.035,0),(0,-.035)],(0,-.555-.018*i if i<3 else -.60,-.98-.20*i),B,n=12)
        tube([(-.34*np.cos(a)+.0,-.56-.03*np.sin(a),-1.32-.13*np.sin(a)) for a in np.linspace(0,np.pi,20)],.016,B)
        tube([(-.30,-.30,-.66),(-.26,-.54,-1.0),(0,-.66,-1.18),(.22,-.56,-1.0),(.30,-.30,-.66)],.030,D); tube([(0,-.66,-1.18),(.06,-.72,-1.50)],.030,D); o=lathe([(0,.03),(.09,.03),(.10,0),(0,-.02)],(0,0,0),B,n=24); o.rotation_euler=(1.4,0,0); o.location=(.06,-.75,-1.58)
    if who=='crackle':
        for i in range(3): lathe([(0,.03),(.045,0),(0,-.03)],(0,-.55-.05*i,-.95-.28*i),D,n=12)
        tube([(.46*np.cos(a),.04+.40*np.sin(a),-.70) for a in np.linspace(0,2*np.pi,40)],.07,m)
    bt=mat('boot',(.10,.06,.04) if who!='crackle' else (.10,.22,.46),.4,coat=.5); tr=mat('trs',(.05,.05,.07) if who!='asyou' else (.16,.13,.11),.9,bump=(50,.3)); sl=m; pw=mat('paw',A(pal['pale'])*.75,.8,bump=(40,.4))
    for s in(-1,1):
        y=s*k*1.6
        if who!='meanwhile': tube([(s*.24,.05,-1.95),(s*.25,y*.4,-2.35),(s*.25,y,-2.68)],.15,tr)
        else: tube([(s*.24,.05,-2.3),(s*.25,y,-2.68)],.10,pw)
        if who=='crackle': lathe([(0,.40),(.20,.40),(.19,.05),(.21,-.22),(0,-.24)],(s*.26,y,-2.62),bt,n=24)
        lathe([(0,.12),(.17,.08),(.21,-.05),(.21,-.14),(0,-.15)],(s*.26,y-.06,-2.78),bt,n=24).scale=(1,1.0,1); o=bpy.context.collection.objects[-1]; 
        ay=s*k; tube([(s*.44,.04,-.92),(s*.68,-.06+ay*.6,-1.28),(s*.56,-.40+ay,-1.56)],.135,sl); lathe([(0,.13),(.11,.09),(.14,0),(.11,-.09),(0,-.13)],(s*.54,-.50+ay,-1.62),pw,n=18); [lathe([(0,.17),(.12,.12),(.17,0),(.12,-.12),(0,-.17)],q,sl,n=20) for q in((s*.44,.04,-.92),(s*.68,-.06+ay*.6,-1.28))]
    if who=='tuned': # the big ear-trumpet he listens at the Set with
        o=lathe([(.03,0),(.05,.25),(.10,.50),(.26,.72),(.29,.73)],(0,0,0),B,n=36); o.location=(.56,-.56+k,-1.66); o.rotation_euler=(.55,.35,0)
    if who=='crackle': # half a coconut in each hand
        for s in(-1,1): o=lathe([(0,-.17),(.12,-.13),(.18,0),(.16,.01),(.10,-.09),(0,-.13)],(0,0,0),mat('co',(.22,.11,.05),.95,bump=(30,1.0)),n=26); o.location=(s*.50,-.68+s*k,-1.60); o.rotation_euler=(1.2,0,-s*.4)
def listener(who,step=0):
    pre=set(bpy.context.collection.objects); child=who=='crackle'; pal=P[who]
    h,hm=head(pal,child,who=='tuned',1.0 if who!='meanwhile' else .7,1.0 if who!='crackle' else 1.18)
    if who=='asyou': # a bowler, worn between the ears, where he supposes a hat goes
        lathe([(0,.36),(.16,.34),(.27,.24),(.30,.05),(.46,.02),(.48,.05),(.46,.0),(.0,0)],(0,-.02,.55),mat('hat',(.05,.045,.05),.55,sheen=.3,bump=(60,.2)),n=50); tube([(.305*np.cos(a),-.02+.305*np.sin(a),.63) for a in np.linspace(0,2*np.pi,40)],.035,mat('hb',(.42,.10,.10),.5))
    if who=='crackle': # a sou'wester
        o=lathe([(0,.40),(.20,.37),(.36,.20),(.42,.02),(.62,-.06),(.63,-.03),(.40,.05)],(0,0,0),mat('sw',(.92,.62,.08),.30,coat=.7,bump=(8,.2)),n=44); o.location=(0,.0,.42); o.rotation_euler=(-.12,0,0)
    if who=='meanwhile': # hair, up, in a bun somebody told her about
        r=np.random.default_rng(2); [lathe([(0,.10),(.09,.06),(.12,0),(.09,-.06),(0,-.10)],(.10*np.cos(a),.12+.10*np.sin(a),.66+.05*(i%2)),mat('bn',A(pal['fur'])*.55,.8,bump=(60,.8)),n=16) for i,a in enumerate(np.linspace(0,2*np.pi,8)[:-1])]; lathe([(0,.12),(.12,.07),(.15,0),(0,-.05)],(0,.12,.76),mat('bn',A(pal['fur'])*.55,.8,bump=(60,.8)),n=20)
    coat(who,step,hm)
    if child: # shorter from the shoulders down
        for o in list(bpy.context.collection.objects):
            if o not in pre and o.name.split('.')[0] in('lathe','tube'): pass
_b3=crew.build
crew.build=lambda who,step=0: listener(who,step) if who in P else _b3(who,step)
def spot(who,p,sc,rz,step=0):
    pre=set(bpy.context.collection.objects); listener(who,step); root=bpy.data.objects.new(who,None); bpy.context.collection.objects.link(root)
    for o in list(bpy.context.collection.objects):
        if o not in pre and o is not root and o.parent is None: o.parent=root
    root.scale=(sc,)*3; root.location=(p[0],p[1],p[2]+2.93*sc); root.rotation_euler=(0,0,rz); return root
if __name__=='__main__':
    a=sys.argv
    if a[1]=='p':
        _c=crew.cam; crew.cam=lambda *q: _c((1.7,-6.8,.25),(0,0,.12 if a[2]!='crackle' else .18),72 if a[2]!='crackle' else 74); _r=crew.render
        def dim(o): bpy.context.scene.view_settings.exposure=-.05; _r(o)
        crew.render=dim; crew.portrait(a[2],a[3],int(a[4]),int(a[5]))
    elif a[1]=='s':
        import inspect; s_=inspect.getsource(crew.sheet).replace(".get(who,.74); bot=-2.95",".get(who,1.52); bot=-2.95"); s_=s_.replace("(384,192)","(768,384)").replace("(96,96)","(192,192)").replace("(92-b[3])","(184-b[3])").replace("c_*96,r*96","c_*192,r*192").replace("px=256","px=384"); exec(s_,crew.__dict__); crew.sheet(a[2],a[3],int(a[4]))
    else: globals()[a[1]](int(a[2]),a[3])
