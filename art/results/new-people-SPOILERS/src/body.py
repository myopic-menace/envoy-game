import sys; sys.path.insert(0,'/tmp/work/art3d')
from kit import *
from head import *
def wingtex(path,pal,seed=1,n=1024):
    r=np.random.default_rng(seed); u=np.abs(np.linspace(-1,1,n))[None]; v=np.linspace(0,1,n)[:,None]; U=np.repeat(u,n,0); V=np.repeat(v,n,1)
    no=gaussian_filter(r.random((n,n)),14); no=(no-no.mean())/no.std(); fi=gaussian_filter(r.random((n,n)),(6,1)); fi=(fi-fi.mean())/fi.std()
    A=np.array; base=A(pal['a'])[None,None]*(1-V[...,None])+A(pal['b'])[None,None]*V[...,None]
    def mx(b,c,t): t=np.clip(t,0,1)[...,None]; return b*(1-t)+A(c)*t
    w=V+.05*np.sin(U*17+1)+.03*np.sin(U*31)+.012*no
    for c,wd,cl in((.20,.012,pal['d']),(.245,.022,pal['c']),(.62,.010,pal['d']),(.80,.035,pal['c']),(.85,.012,pal['d'])): base=mx(base,cl,1.4-np.abs(w-c)/wd)
    for (cu,cv,R) in((.50,.44,.13),(.76,.33,.055)):
        d=np.hypot((U-cu)*1.25,(V-cv))+.004*no
        base=mx(base,pal['d'],(R*1.18-d)/.012); base=mx(base,pal['c'],(R-d)/.01); base=mx(base,pal['spot'],(R*.72-d)/.01); base=mx(base,pal['d'],(R*.42-d)/.01); base=mx(base,(1,.95,.85),(R*.13-np.hypot((U-cu+.02)*1.25,V-cv+.03))/.006)
    vein=np.abs(np.sin(np.arctan2(V+.12,U+.02)*14)); base=mx(base,pal['d'],(.10-vein)/.10*.35)
    st=r.random((n,n))>.9994; st=gaussian_filter(st.astype(float),1.5); base=mx(base,pal['c'],st*9*(V>.1))
    base*=(1+.05*no+.06*fi)[...,None]; base=np.clip(base,0,1)
    from PIL import Image; Image.fromarray((np.where(base<=.0031308,base*12.92,1.055*base**(1/2.4)-.055)*255).astype(np.uint8)).save(path)
def cloak(texp,top=-.84,hem=-2.95,open_=.42,r0=.40,r1=1.02,sway=0,yoff=.08,lift=0):
    nu,nv=241,100; u=np.linspace(-1,1,nu); v=np.linspace(0,1,nv); Uu,Vv=np.meshgrid(u,v); ph=Uu*np.pi*(1-open_*(.35+.65*Vv)*.6)
    rad=r0+(r1-r0)*(Vv**.62); shoulder=.17*np.exp(-((Vv-.17)/.13)**2)*np.abs(np.sin(ph))**1.5
    fold=(.02+.075*Vv)*np.sin(ph*9+.6*np.sin(Vv*3))+.03*Vv*np.sin(ph*17+2)
    R=rad+shoulder+fold; hemz=hem+.10*np.cos(ph*4)*1+.03*np.sin(ph*18)
    z=top+(hemz-top)*Vv+.10*np.exp(-(Vv/.08)**2)*0
    X=np.sin(ph)*R*(1.02); Y=np.cos(ph)*R*.80+yoff+sway*Vv**2
    P=np.stack([X,Y,z],-1).reshape(-1,3); idx=[(j*nu+i,j*nu+i+1,(j+1)*nu+i+1,(j+1)*nu+i) for j in range(nv-1) for i in range(nu-1)]
    m=mat('cloak',(1,1,1),.85,sheen=.5,tex=texp,bump=(60,.25)); o=mesh('cloak',P,idx,m)
    uv=o.data.uv_layers.new(name='UV'); L=np.zeros(len(o.data.loops),int); o.data.loops.foreach_get('vertex_index',L); UV=np.stack([(Uu+1)/2,1-Vv],-1).reshape(-1,2)[L]; uv.data.foreach_set('uv',UV.astype(np.float32).ravel())
    md=o.modifiers.new('s','SOLIDIFY'); md.thickness=.035; md.offset=0
    return P.reshape(nv,nu,3)
def lathe(prof,c,mt,n=48,name='lathe',scale=1):
    p=np.array(prof,float)*scale; a=np.linspace(0,2*np.pi,n,endpoint=False); V=[(r*np.cos(t)+c[0],r*np.sin(t)+c[1],z+c[2]) for r,z in p for t in a]
    F_=[(j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i) for j in range(len(p)-1) for i in range(n)]
    return mesh(name,V,F_,mt)
def tube(path,r,mt,name='tube'):
    c=bpy.data.curves.new(name,'CURVE'); c.dimensions='3D'; c.bevel_depth=r; c.bevel_resolution=4; s=c.splines.new('POLY'); s.points.add(len(path)-1)
    for q,p in zip(s.points,path): q.co=(*p,1)
    c.materials.append(mt); o=bpy.data.objects.new(name,c); bpy.context.collection.objects.link(o); return o
JAR=[(0,-.30),(.13,-.30),(.21,-.22),(.25,-.08),(.235,.06),(.17,.16),(.095,.22),(.085,.30),(.12,.335),(.10,.335),(.07,.30),(.0,.29)]
def jar(c,s=1,col=(.42,.17,.09),glaze=(.09,.20,.24)):
    clay=mat('clay',col,.55,noise=(5,tuple(np.array(col)*.6)),bump=(35,.3)); lathe(JAR,c,clay,scale=s)
    g=mat('glaze',glaze,.18,coat=.6); band=[(.2525,-.10),(.262,-.06),(.262,0),(.2475,.045)]; lathe(band,c,g,scale=s)
    cord=mat('cord',(.42,.30,.17),.9,bump=(80,.6)); a=np.linspace(0,2*np.pi,40)
    tube([(c[0]+.10*s*np.cos(t),c[1]+.10*s*np.sin(t),c[2]+.235*s) for t in a],.018*s,cord)
    return cord
WPAL={'dusk':dict(a=(.10,.045,.07),b=(.27,.12,.12),c=(.80,.55,.33),d=(.035,.018,.03),spot=(.10,.30,.38)),
 'ash':dict(a=(.13,.13,.16),b=(.34,.32,.33),c=(.84,.79,.68),d=(.05,.05,.065),spot=(.55,.24,.12)),
 'fern':dict(a=(.04,.09,.08),b=(.13,.24,.16),c=(.78,.80,.50),d=(.015,.035,.035),spot=(.62,.24,.30)),
 'gold':dict(a=(.30,.12,.035),b=(.62,.30,.09),c=(.98,.84,.55),d=(.12,.04,.02),spot=(.12,.35,.40))}
def ruff(pal,hm,z=-.80,r=.40,n=9000,L=.36,col=None):
    a=rng.uniform(0,2*np.pi,n); h=rng.uniform(-.14,.12,n); front=np.clip(-np.cos(a),-1,1)
    P=np.stack([np.sin(a)*r*(1+.15*rng.random(n)),np.cos(a)*r*.85+.08,z+h-.05*front],-1); d=nrm(np.stack([np.sin(a),np.cos(a),-.55+h*4],-1)+rng.normal(0,.16,(n,3)))
    t=np.linspace(0,1,7); l=L*rng.uniform(.6,1.15,n); Q=P[:,None]+d[:,None]*(t[None,:,None]*l[:,None,None]); Q[...,2]-=.35*(t**2)*l[:,None]
    from scipy.spatial import cKDTree
    g=rng.choice(n,n//30,replace=False); _,j=cKDTree(P[g]).query(P); Q=Q*(1-.4*t[None,:,None])+Q[g][j]*.4*t[None,:,None]
    A=np.array; c=A(pal['pale'])*(.75+.35*rng.random((n,1))); c=c[:,None]*(.45+.65*t[None,:,None]); strands('ruff',Q,.0062*(1-t)**.6+.0006,np.clip(c,0,1),hm)
def torso(cloth=(.30,.24,.20),sash=(.55,.30,.12)):
    f=F((-.8,-.7,-2.6),(.8,.8,-.7),70); f.add(f.cap((0,.06,-1.0),(0,.05,-2.2),.36,.40)); f.add(f.cap((-.40,.05,-1.12),(.40,.05,-1.12),.20),.15)
    f.mesh('torso',mat('cloth',cloth,.9,noise=(7,tuple(np.array(cloth)*.7)),bump=(45,.7),sheen=.3))
    sm_=mat('sash',sash,.8,bump=(50,.6)); 
    for k in range(5): # crossed wrap over the chest
        t=np.linspace(-1,1,30); tube([(x*.44,-.36+.20*x*x+.01*k,-1.12-.07*k-.30*x*(1 if k%2 else 1)) for x in t],.036,sm_)

def dress(who,seed=1,jarpos=(.30,-.62,-1.62),jarcol=None):
    child=who=='gold'; pal=PAL[who]; h,hm=moth_head(pal,child=child,elder=who=='ash')
    wingtex(f'/tmp/work/wing_{who}.png',WPAL[who],seed); cloak(f'/tmp/work/wing_{who}.png'); ruff(pal,hm)
    C={'dusk':((.16,.17,.24),(.60,.32,.10)),'ash':((.24,.20,.17),(.18,.24,.30)),'fern':((.28,.16,.13),(.65,.55,.30)),'gold':((.15,.24,.25),(.70,.30,.14))}[who]; torso(*C)
    G={'dusk':(.09,.20,.24),'ash':(.30,.12,.07),'fern':(.55,.42,.16),'gold':(.10,.16,.34)}[who]
    j=jarpos; cord=jar(j,1.15,glaze=G); tube([(j[0]+(-.62)*t,j[1]+.02+.30*max(0,t-.5),j[2]+.28+.42*t) for t in np.linspace(0,1,24)],.024,cord)
    for o in list(bpy.context.collection.objects):
        if o.name.split('.')[0] in ('cloak','ruff','torso','tube','lathe'): o.location.z+=.27
    return pal,hm
if __name__=='__main__':
    who=sys.argv[1]; out=sys.argv[2]; S=int(sys.argv[3]); px=int(sys.argv[4])
    reset(S,(px,px),threads=2); world((.06,.06,.16),.35); dress(who)
    bpy.context.scene.view_settings.exposure=.55; cam((1.7,-5.2,-.15),(.0,0,-.02),67 if who!='gold' else 72)
    area((-3,-4,3.0),(0,0,-.2),1.1,430,(1,.82,.60)); area((3.4,1.6,1.6),(0,0,-.1),1.2,330,(.70,.45,1)); area((2.6,-4,.5),(0,0,-.2),2.5,120,(.9,.75,.85))
    bpy.context.scene.render.film_transparent=True; render(out)
    from PIL import Image
    im=Image.open(out).convert('RGBA').transpose(Image.FLIP_LEFT_RIGHT); W=im.width; x=np.linspace(0,1,W)[None,:,None]; y=np.linspace(0,1,W)[:,None,None]
    bg=(np.array([20,26,62])*(1-x)+np.array([62,28,92])*x)*(1.12-.45*y); n=gaussian_filter(np.random.default_rng(3).normal(0,1,(W,W)),W/26); bg=bg*(1+.05*n/n.std())[...,None]
    B=Image.fromarray(np.clip(bg,0,255).astype(np.uint8)).convert('RGBA'); B.alpha_composite(im); B.convert('RGB').save(out.replace('.png','.jpg'),quality=95)
