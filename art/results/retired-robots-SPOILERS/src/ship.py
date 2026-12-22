import sys; sys.path.insert(0,'/tmp/work/art3d')
from body import *
from PIL import Image
def stars_bg(W,H,seed,cols,glow=None):
    r=np.random.default_rng(seed); n=np.zeros((H,W)); 
    for sc,a in((160,1),(80,.55),(40,.3),(18,.16),(8,.08)): g=gaussian_filter(r.normal(0,1,(H,W)),sc/1.0); n+=a*g/g.std()
    m=np.zeros((H,W)); 
    for sc,a in((140,1),(60,.5),(24,.25)): g=gaussian_filter(r.normal(0,1,(H,W)),sc); m+=a*g/g.std()
    n=(n-n.min())/(n.max()-n.min()); m=(m-m.min())/(m.max()-m.min())
    c0,c1,c2,c3=[np.array(c,float) for c in cols]
    t=np.clip((n-.35)/.5,0,1)[...,None]; b=c0*(1-t)+c1*t; t=np.clip((m*n-.32)/.35,0,1)[...,None]**1.3; b=b*(1-t)+c2*t; t=np.clip((m*n-.5)/.3,0,1)[...,None]**1.5; b=b*(1-t)+c3*t
    lay=np.zeros((H,W,3))
    for k,(cnt,sg,am) in enumerate(((W*H//700,.6,900),(W*H//5000,.95,3400),(W*H//60000,1.7,15000))):
        s=np.zeros((H,W,3)); y=r.integers(0,H,cnt); x=r.integers(0,W,cnt); tint=np.array([[.75,.85,1],[1,.9,.75],[1,1,1]])[r.integers(0,3,cnt)]; s[y,x]=tint*r.uniform(.3,1,(cnt,1))
        lay+=gaussian_filter(s,(sg,sg,0))*am*.5
    return np.clip(b+lay*(.5+.5*(1-t)),0,255)
def sail(texp,side,o,scale=1,spread=1.0,fold=0):
    nu,nv=40,50; u=np.linspace(0,1,nu); v=np.linspace(0,1,nv); U,V=np.meshgrid(u,v)
    a=np.radians(-34+ (V*122))*spread; L=(2.7*np.sin(np.clip(.25+V*.95,0,1)*np.pi)**.55+.55-.75*np.exp(-((V-.62)/.10)**2)); R=U*L
    X=side*(.42+np.cos(a)*R); Y=-np.sin(a)*R*1.0+.1; Z=.16+R*.30*(1-U*.25)+.09*np.sin(V*np.pi*9)*U
    P=np.stack([X,Y,Z],-1).reshape(-1,3)*scale+np.array(o); idx=[(j*nu+i,j*nu+i+1,(j+1)*nu+i+1,(j+1)*nu+i) for j in range(nv-1) for i in range(nu-1)]
    m=mat('sail',(1,1,1),.6,tex=texp); nt=m.node_tree; b=nt.nodes['Principled BSDF']; 
    for l in list(nt.links):
        if l.to_socket==b.inputs['Base Color']: src=l.from_socket
    nt.links.new(src,b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=.32
    ob=mesh('sail',P,idx,m); uv=ob.data.uv_layers.new(name='UV'); Lp=np.zeros(len(ob.data.loops),int); ob.data.loops.foreach_get('vertex_index',Lp)
    UV=np.stack([.5+.5*V,1-U*.92],-1).reshape(-1,2)[Lp]; uv.data.foreach_set('uv',UV.astype(np.float32).ravel()); return ob
def ship(o=(0,0,0),s=1,who='dusk',lit=False,sails=True,seed=1):
    """moth ship nose toward -Y"""
    o=np.array(o,float); before=set(bpy.data.objects)
    C={'dusk':(.16,.07,.055),'ash':(.12,.12,.13),'fern':(.05,.10,.08),'gold':(.30,.14,.05)}[who]
    hull=mat('hull',C,.42,coat=.35,noise=(4,tuple(np.array(C)*.45)),bump=(18,.35)); brass=mat('brass',(.55,.36,.15),.35,metal=1,bump=(40,.2))
    f=F((-1,-1.9,-1),(1,2.0,1),90); f.add(f.ell((0,-.2,0),(.55,1.35,.50))); f.add(f.ell((0,1.0,.05),(.34,.75,.32)),.25); f.add(f.ell((0,-1.15,-.05),(.32,.42,.30)),.2); f.mesh('hull',hull)
    for y in np.linspace(-1.15,1.2,9):
        q=max(0,1-((y+.2)/1.35)**2)**.5*.55 if y<.8 else .36; a=np.linspace(0,2*np.pi,48); tube([(np.cos(t)*(q+.012),y,np.sin(t)*(q*.91+.012)) for t in a],.022,brass)
    win=mat('win',(1,.62,.25),.3,emit=14 if lit else 0,emitcol=(1,.62,.25)) if lit else mat('win',(.02,.03,.05),.08,coat=1)
    dark=mat('dwin',(.02,.03,.05),.08,coat=1)
    for i,(x,y,z) in enumerate([(.30,-1.0,.16),(-.30,-1.0,.16),(.47,-.35,.22),(-.47,-.35,.22),(.45,.15,.20),(-.45,.15,.20)]):
        w=F((x-.2,y-.2,z-.2),(x+.2,y+.2,z+.2),30); w.add(w.ell((x,y,z),((.14,.15,.13) if lit and i==2 else (.085,.10,.085)))); w.mesh('win',win if (i==2 or not lit) else dark)
    pal=PAL[who]; hm=hair_mat()
    for sd in(-1,1):
        t=np.linspace(0,1,40); path=np.stack([sd*(.12+.55*t**1.4),-1.45-.75*t+.25*t**2,.18+.62*t-.2*t*t],-1); strands('ant',path[None],(.020*(1-t)**.5+.005)[None],np.tile(np.array((.5,.35,.16)),(1,1)),hm)
        n=90; i=np.linspace(4,38,n); P0=np.stack([np.interp(i,range(40),path[:,k]) for k in range(3)],-1); k=np.linspace(0,1,4)
        for q in(-1,1): 
            D=np.array([q*.75*sd,-.35,.25*q]); D/=np.linalg.norm(D); w=.20*np.sin(i/39*np.pi)**.6; strands('barb',P0[:,None]+D*(k[None,:,None]*w[:,None,None]),.007*(1-k)**.5+.002,np.tile(np.array((.75,.6,.36)),(n,1)),hm)
    if sails:
        tp=f'/tmp/work/wing_{who}.png'
        if not os.path.exists(tp): wingtex(tp,WPAL[who],seed)
        for sd in(-1,1): sail(tp,sd,(0,0,0))
        spar=mat('spar',(.35,.22,.10),.6)
        for sd in(-1,1):
            for V in(0,.28,.5,.78,1):
                a=np.radians(-34+V*122); L=2.7*np.sin(np.clip(.25+V*.95,0,1)*np.pi)**.55+.55-.75*np.exp(-((V-.62)/.10)**2)
                tube([(sd*(.42+np.cos(a)*R),-np.sin(a)*R+.1,.17+R*.30*(1-R/L*.25)+.09*np.sin(V*np.pi*9)*R/L) for R in np.linspace(0,L,14)],.022,spar)
    root=bpy.data.objects.new('ship',None); bpy.context.collection.objects.link(root)
    for ob in set(bpy.data.objects)-before-{root}: ob.parent=root
    root.location=o; root.scale=(s,s,s); return root
def comp(png,bg,out,glow=0):
    im=Image.open(png).convert('RGBA'); B=Image.fromarray(bg.astype(np.uint8)).convert('RGBA'); B.alpha_composite(im); a=np.array(B.convert('RGB')).astype(np.float32)
    if glow:
        q=np.array(Image.fromarray(a.astype(np.uint8)).resize((a.shape[1]//4,a.shape[0]//4))).astype(np.float32); q=np.clip(q-150,0,255); q=gaussian_filter(q,(7,7,0))+.6*gaussian_filter(q,(18,18,0)); q=np.array(Image.fromarray(np.clip(q,0,255).astype(np.uint8)).resize((a.shape[1],a.shape[0]),Image.BICUBIC)).astype(np.float32); a=a+q*glow
    Image.fromarray(np.clip(a,0,255).astype(np.uint8)).save(out,quality=93)
def dup(root,o,s,rz=0,ry=0,rx=0):
    m={}; 
    for ob in [root]+list(root.children):
        c=ob.copy(); m[ob]=c; bpy.context.collection.objects.link(c)
    for ob,c in m.items():
        if ob is not root: c.parent=m[root]
    r=m[root]; r.location=o; r.scale=(s,s,s); r.rotation_euler=(rx,ry,rz); return r
def scene_string(out,S,W):
    H=W*10//16; reset(S,(W,H),True); world((.10,.14,.34),.35)
    R=[ship(who=w) for w in('dusk','ash','fern','gold')]
    for r in R: r.location=(0,0,-500)
    n=26; t=np.linspace(0,1,n); P=[]
    for i in range(n):
        d=3.5+i*6.6; P.append(np.array([-2.2-1.6*i+ 7.5*np.sin(i*.17)*1.0+ i*i*.095, d*1.05, -1.0+1.9*np.sin(i*.22)+.16*i]))
    r=np.random.default_rng(5); cord=mat('cable',(.30,.22,.13),.8)
    for i,p in enumerate(P):
        q=P[i-1] if i else 2*P[0]-P[1]; dr=q-p; rz=math.atan2(dr[0],-dr[1]); rx=-math.atan2(dr[2],math.hypot(dr[0],dr[1]))
        dup(R[i%4 if i else 0],p,.92+.22*r.random(),rz=rz,rx=-rx,ry=r.normal(0,.12))
        if i: 
            a,b=P[i-1],P[i]; k=np.linspace(0,1,24); tube([a*(1-x)+b*x+np.array([0,0,-.55*4*x*(1-x)]) for x in k],.035,cord)
    cam((5.2,-9.0,8.0),(-1.9,12.5,1.0),29)
    s=area((40,30,26),(0,20,0),10,60000,(.55,.70,1)); area((-16,-14,16),(0,6,0),5,11000,(1,.76,.58))
    render('/tmp/work/_s.png'); bg=stars_bg(W,H,11,[(12,12,42),(34,34,96),(96,64,150),(222,140,170)]); comp('/tmp/work/_s.png',bg,out,.5)

def scene_swap(out,S,W):
    H=W*10//16; reset(S,(W,H)); world((.05,.04,.10),.5); bpy.context.scene.view_settings.exposure=.45
    pal,hm=dress('gold',jarpos=(9,9,9))
    wood=mat('tb',(.30,.15,.075),.45,noise=(2.2,(.17,.08,.04)),bump=(12,.3),coat=.2)
    bpy.ops.mesh.primitive_cube_add(size=1,location=(0,-2.35,-1.22)); o=bpy.context.object; o.scale=(9,2.6,.24); bv=o.modifiers.new('b','BEVEL'); bv.width=.12; bv.segments=4; o.data.materials.append(wood)
    z=-1.10; cord=jar((-.86,-2.45,z+.30*1.55),1.55,glaze=(.10,.16,.34))
    st=mat('steel',(.62,.64,.68),.24,metal=1,bump=(60,.05)); teal=mat('teal',(.03,.20,.22),.35,coat=.6); lathe([(0,0),(.30,0),(.33,.04),(.33,.78),(.29,.90),(.15,.98),(.15,1.10),(.19,1.10),(.19,1.26),(0,1.27)],(.86,-2.35,z),st,n=64); lathe([(.334,.26),(.342,.28),(.342,.56),(.334,.58)],(.86,-2.35,z),teal,n=64)
    # each other's cord, crossed
    red=mat('rcord',(.45,.08,.07),.9,bump=(60,.5)); t=np.linspace(0,1,40)
    tube([(-.86+.35*np.cos(a),-2.45+.35*np.sin(a),z+.50) for a in np.linspace(0,2*np.pi,50)],.028,red); tube([(.86+.345*np.cos(a),-2.35+.345*np.sin(a),z+.14) for a in np.linspace(0,2*np.pi,50)],.030,cord)
    tube([(.55-1.05*q,-2.75-.25*np.sin(q*np.pi),z+.03+.0*q) for q in t],.030,cord); tube([(-.55+1.05*q,-2.85-.12*np.sin(q*2*np.pi),z+.085*np.sin(q*np.pi)+.03) for q in t],.028,red)
    cup=[(0,.02),(.10,.02),(.12,.05),(.135,.22),(.12,.22),(.10,.06),(0,.05)]
    lathe([(r,.24-zz) for r,zz in cup],(-1.95,-2.2,z),mat('c1',(.15,.28,.32),.35,coat=.4),scale=1.3); lathe(cup,(1.85,-2.5,z),mat('c2',(.62,.25,.14),.35,coat=.4),scale=1.3)
    # wall cloth behind
    U,V=np.meshgrid(np.linspace(0,1,90),np.linspace(0,1,40)); P=np.stack([-6+12*U,3.2-.18*np.sin(U*40)*(.4+V),3.6-6.5*V],-1).reshape(-1,3); wingtex('/tmp/work/wing_dusk.png',WPAL['dusk'])
    h=mesh('hang',P,[(j*90+i,j*90+i+1,(j+1)*90+i+1,(j+1)*90+i) for j in range(39) for i in range(89)],mat('hang',(1,1,1),.9,tex='/tmp/work/wing_dusk.png')); uv=h.data.uv_layers.new(name='UV'); Lp=np.zeros(len(h.data.loops),int); h.data.loops.foreach_get('vertex_index',Lp); uv.data.foreach_set('uv',np.stack([U*3.0+.5,(1-V)*1.7],-1).reshape(-1,2)[Lp].astype(np.float32).ravel())
    c=cam((.25,-7.4,.75),(.05,-1.2,-.28),44); c.data.dof.use_dof=True; c.data.dof.focus_distance=5.6; c.data.dof.aperture_fstop=.9
    area((-3.6,-4.6,2.6),(0,-1,-.5),1.4,420,(1,.72,.42)); area((4,-.5,2.6),(0,-.6,0),1.6,260,(.62,.55,1)); area((0,1.5,4),(0,3.2,0),3,160,(1,.6,.4)); area((2.5,-6,1),(0,-1,-.3),3,90,(.9,.75,.8))
    render('/tmp/work/_w.png'); comp('/tmp/work/_w.png',np.zeros((H,W,3)),out,.25)
def scene_lamp(out,S,W):
    H=W*10//16; reset(S,(W,H),True); world((.12,.10,.24),.4); bpy.context.scene.view_settings.exposure=.3
    r=ship(who='dusk',lit=True); r.rotation_euler=(math.radians(4),math.radians(-20),math.radians(14))
    cam((9.6,-5.0,5.2),(-.9,.2,.55),44); area((-14,10,8),(0,0,0),4,5200,(1,.80,.55)); area((9,-10,3),(0,0,0),6,420,(.55,.60,1)); point((1.15,-.45,.35),14,(1,.6,.25),.1)
    render('/tmp/work/_l.png'); bg=stars_bg(W,H,23,[(9,9,34),(26,24,74),(74,48,124),(190,120,140)])
    yy,xx=np.mgrid[0:H,0:W].astype(np.float32); k=W/1280; X=(xx-300*k)/k; Yv=(yy-215*k)/k; d=np.hypot(X,Yv); a=math.radians(-22); u=X*math.cos(a)+Yv*math.sin(a); v=-X*math.sin(a)+Yv*math.cos(a); e=np.hypot(u,v/.30)
    g=np.array([255,214,150.]); bg=bg+g*(np.exp(-np.clip(d-58,0,None)/60)*.75)[...,None]; ring=(np.exp(-((e-150)/9)**2)*.95+np.exp(-((e-176)/5)**2)*.55+np.exp(-((e-126)/4)**2)*.4); front=(v>0)|(d>60); disc=np.clip((60-d)/2,0,1)
    bg=bg*(1-disc[...,None])+np.array([255,244,214.])*disc[...,None]; bg=bg+np.array([255,206,140.])*(ring*np.where(front,1,0))[...,None]
    # the world below, gardens in rings of light
    cx,cy,R=820*k,1720*k,1130*k; D=np.hypot(xx-cx,yy-cy); m=np.clip((R-D)/(2*k),0,1); n=gaussian_filter(np.random.default_rng(8).normal(0,1,(H,W)),26*k); n/=n.std(); depth=np.clip((R-D)/(420*k),0,1)
    p=np.array([38,58,74.])*(1+.18*n[...,None])*(1.1-.3*depth[...,None]); bg=bg*(1-m[...,None])+p*m[...,None]; bg=bg+np.array([120,150,190.])*(np.exp(-np.abs(R-D)/(12*k))*.8)[...,None]
    q=np.random.default_rng(12)
    L=np.zeros((H,W)); 
    for _ in range(26):
        gx=q.uniform(300,1280)*k; gy=q.uniform(640,790)*k; 
        if np.hypot(gx-cx,gy-cy)>R-14*k: continue
        s0=q.uniform(8,30)*k*(.6+.8*(gy/k-630)/160)
        for rr in(1,.66,.33):
            t=np.linspace(0,2*np.pi,int(60*rr)+6); X_=(gx+s0*rr*np.cos(t)).astype(int); Y_=(gy+s0*rr*.32*np.sin(t)).astype(int); ok=(X_>=0)&(X_<W)&(Y_>=0)&(Y_<H); L[Y_[ok],X_[ok]]=1
    bg=bg+np.array([255,196,110.])*((gaussian_filter(L,.7*k)*1.15+gaussian_filter(L,5*k)*1.5)*m)[...,None]
    comp('/tmp/work/_l.png',np.clip(bg,0,255),out,.45)
if __name__=='__main__': globals()['scene_'+sys.argv[1]](sys.argv[2],int(sys.argv[3]),int(sys.argv[4]))
