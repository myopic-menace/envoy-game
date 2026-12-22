import sys; sys.path.insert(0,'/tmp/work/art3d')
from kit import *
import time
def moth_head(pal,child=False,dens=1.0,fine=True,elder=False):
    """Head centred at origin, facing -Y. returns nothing; builds objects."""
    fz=.62
    f=F((-1,-1.05,-1.0),(1,1,1),110 if fine else 60)
    f.add(f.ell((0,.05,.1),(.56,.58,.56)))          # skull
    f.add(f.ell((0,-.27,-.13),(.37,.36,.34)),.18)    # face front
    f.add(f.ell((0,-.50,-.27),(.15,.19,.13)),.14)    # small muzzle
    f.add(f.ell((.27,-.24,-.24),(.2,.2,.18)),.12); f.add(f.ell((-.27,-.24,-.24),(.2,.2,.18)),.12)
    f.add(f.cap((0,.12,-.35),(0,.14,-1.0),.27,.33),.15)
    ex,ey,ez,er=.265,-.375,.02,(.205 if child else .182)
    for s in(-1,1): f.cut(f.ell((s*ex,ey-.07,ez),(er*.98,er*.8,er*.92)),.05)
    # smile crease
    skin=mat('skin',np.array(pal['mask'])*.8,.8)
    h=f.mesh('head',skin); hm=hair_mat()
    # eyes
    em=bpy.data.materials.new('eye'); em.use_nodes=True; nt=em.node_tree; b=nt.nodes['Principled BSDF']
    b.inputs['Roughness'].default_value=.04; b.inputs['Coat Weight'].default_value=1; b.inputs['Specular IOR Level'].default_value=.8
    a=nt.nodes.new('ShaderNodeAttribute'); a.attribute_name='Col'; nt.links.new(a.outputs['Color'],b.inputs['Base Color'])
    nt.links.new(a.outputs['Color'],b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=.35
    for s in(-1,1):
        U,V=np.meshgrid(np.linspace(0,2*np.pi,65),np.linspace(0,np.pi,41)); S=np.stack([np.sin(V)*np.cos(U),np.sin(V)*np.sin(U),np.cos(V)],-1).reshape(-1,3)
        g=nrm(np.array([s*.42,-1,.05]))
        ang=np.degrees(np.arccos(np.clip(S@g,-1,1))); c=np.zeros((len(S),3)); 
        t=np.clip((ang-34)/7,0,1)[:,None]; t2=np.clip((ang-54)/10,0,1)[:,None]
        rad=.75+.25*np.sin(np.arctan2(S[:,2],S[:,0])*28)[:,None]
        iris=np.array(pal['iris'])*rad*(.5+.7*np.clip((ang-34)/18,0,1))[:,None]
        c=np.array([.004,.003,.006])*(1-t)+iris*t; c=c*(1-t2)+np.array([.02,.012,.02])*t2
        idx=[(j*65+i,j*65+i+1,(j+1)*65+i+1,(j+1)*65+i) for j in range(40) for i in range(64)]
        mesh('eye',S*er*.93+np.array([s*ex,ey+.055,ez]),idx,em,colors=c)
        # lids (upper) : soft dark rim of short strands
        th=np.linspace(-.15*np.pi,1.15*np.pi,150); 
        for ring,(lw,ln) in enumerate([(1.0,.06),(1.05,.09)]):
            base=np.stack([s*ex+np.cos(th)*er*lw*.98,ey-.045+0*th+np.abs(np.cos(th)*1.0)**2*(.05+.09*((np.cos(th)*s)>0)),ez+np.sin(th)*er*lw*.9],-1)
            d=nrm(np.stack([np.cos(th)*.8,-.35+0*th,np.sin(th)*.9+.1],-1)+rng.normal(0,.12,(150,3)))
            t_=np.linspace(0,1,5); P=base[:,None]+d[:,None]*t_[None,:,None]*ln; P[...,1]+=(t_**2)*.07
            strands('lash',P,.0075*(1-t_)**.7+.0008,np.tile(np.array(pal['mask'])*.6,(150,1)),hm)
    lids=[]; lidm=mat('lid',np.array(pal['mask'])*1.3,.7)
    for s in(-1,1):
        U,V=np.meshgrid(np.linspace(0,2*np.pi,49),np.linspace(0,np.pi*(.22 if child else (.36 if elder else .29)),14)); S=np.stack([np.sin(V)*np.cos(U),np.sin(V)*np.sin(U),np.cos(V)],-1).reshape(-1,3)
        a=math.radians(24); R=np.array([[1,0,0],[0,math.cos(a),-math.sin(a)],[0,math.sin(a),math.cos(a)]]); b_=-s*math.radians(12); R2=np.array([[math.cos(b_),0,math.sin(b_)],[0,1,0],[-math.sin(b_),0,math.cos(b_)]])
        S=S@(R2@R).T
        idx=[(j*49+i,j*49+i+1,(j+1)*49+i+1,(j+1)*49+i) for j in range(13) for i in range(48)]
        lo=mesh('lid',S*er*1.0+np.array([s*ex,ey+.055,ez]),idx,lidm)
        lids.append(lo)
    # nose + mouth
    nose=mat('nose',pal['nose'],.35,sss=.2,coat=.3); g=F((-.12,-.85,-.34),(.12,-.55,-.1),40)
    g.add(g.ell((0,-.70,-.205),(.058,.045,.034)),.02); g.mesh('nose',nose)
    def eyed(P): return np.minimum(np.linalg.norm(P-np.array([ex,ey,ez]),axis=1),np.linalg.norm(P-np.array([-ex,ey,ez]),axis=1))
    mouth=lambda P: np.abs(P[:,2]+.345-.9*np.abs(P[:,0])**1.6)+10*np.maximum(0,np.abs(P[:,0])-.2)+3*np.maximum(0,P[:,1]+.42)
    def length(P):
        e=eyed(P); front=np.clip((P[:,1]+.62)/.75,0,1); L=.055+.16*front+.06*np.clip(P[:,2]-.2,0,1)
        L=np.where(e<er*1.02,0,L*np.clip((e-er*.95)/.12,.25,1)); L=np.where(np.linalg.norm(P-np.array([0,-.70,-.205]),axis=1)<.075,0,L)
        L=np.where(mouth(P)<.02,0,L)
        L+=.17*np.clip((-.2-P[:,2])/.4,0,1)*np.clip((P[:,1]+.45)/.4,0,1)
        return L
    def flow(P,N):
        c=np.array([0,-.72,-.15]); d=nrm(P-c); d[:,1]+=.35; d[:,2]+=.18*np.sign(P[:,2]+.1)-.05; return d
    A=np.array
    def cols(P):
        e=eyed(P); base=A(pal['fur'])[None]*np.ones((len(P),1)); 
        def mixc(b,c,t): t=np.clip(t,0,1)[:,None]; return b*(1-t)+A(c)*t
        base=mixc(base,pal['pale'],1.3-np.linalg.norm((P-A([0,-.62,-.2]))/A([.42,.42,.30]),axis=1))   # pale muzzle
        base=mixc(base,pal['pale'],.95-np.abs(P[:,0])/.085)                       # blaze up the brow
        base=mixc(base,pal['mask'],(1.5-e/er)*2.2*(P[:,1]<.0))                                        # ring round eyes
        st=np.sin(P[:,2]*22+np.abs(P[:,0])*9); base=mixc(base,pal['mask'],(st-.35)*2*np.clip((P[:,1]+.28)/.2,0,1)*.9) # bands behind
        # star freckles
        return base
    fur(h,int(170000*dens),length,flow,cols,hm,lift=.2,rad=.0036,clump=.38,droop=.1,jit=.14)
    for lo in lids:
        fur(lo,6000,lambda P:np.full(len(P),.05),lambda P,N:np.tile(np.array([0,-.5,-1.]),(len(P),1)),lambda P:np.tile(A(pal['mask'])*1.4+A(pal['fur'])*.22,(len(P),1)),hm,lift=.12,rad=.0034,clump=.3)
    # brow tufts
    for s in(-1,1):
        n=420; q=rng.random(n); P0=np.stack([s*(.10+.24*q),-.46+.16*q**2-.02,.245+.05*np.sin(q*3)+rng.normal(0,.012,n)],-1)
        d=nrm(np.stack([s*(.35+.7*q),-.25+0*q,.75-.35*q],-1)+rng.normal(0,.13,(n,3))); t=np.linspace(0,1,6); Q=P0[:,None]+d[:,None]*(t[None,:,None]*((.17+.10*elder)*rng.uniform(.6,1.1,n))[:,None,None]); Q[...,1]+=.10*t**2; Q[...,2]-=.05*t**2
        strands('brow',Q,.0045*(1-t)**.6+.0005,np.tile(A(pal['pale']),(n,1)),hm)
    # antennae: feathered
    for s in(-1,1):
        t=np.linspace(0,1,70); L=.95 if not child else .7
        A0=A([s*.16,-.18,.60]); path=A0+np.stack([s*(.14*t+.62*t**1.7)*L,(-.20*np.sin(t*2.6)+.12*t**2)*L,(.78*t-.30*t**2.4)*L],-1)
        strands('ant',path[None],(.021*(1-t)**.6+.004)[None],np.tile(A(pal['ant']),(1,1)),hm)
        T=nrm(np.gradient(path,axis=0)); up=A([0,-1,0.]); B=nrm(np.cross(T,up)); 
        n=260; i=np.linspace(4,68,n); ti=i/69; P0=np.stack([np.interp(i,range(70),path[:,k]) for k in range(3)],-1); Ti=np.stack([np.interp(i,range(70),T[:,k]) for k in range(3)],-1); Bi=np.stack([np.interp(i,range(70),B[:,k]) for k in range(3)],-1)
        w=.235*np.sin(np.clip(ti*1.06,0,1)*np.pi)**.6*L; k=np.linspace(0,1,6)
        for sd in(-1,1):
            D=nrm(Bi*sd+Ti*.55+rng.normal(0,.05,Bi.shape)); PP=P0[:,None]+D[:,None]*(k[None,:,None]*w[:,None,None]); PP+=Ti[:,None]*(k[None,:,None]**2)*w[:,None,None]*.45; PP[...,1]-=.12*(k**2)*w[:,None]
            c=A(pal['ant'])[None,None]*(1-k[None,:,None])+A(pal['anttip'])[None,None]*k[None,:,None]; strands('barb',PP,.0075*(1-k)**.5+.0014,np.repeat(c,n,0),hm)
    return h,hm
PAL={
 'dusk':dict(fur=(.33,.20,.24),pale=(.86,.70,.55),mask=(.055,.03,.05),iris=(.75,.30,.06),nose=(.08,.04,.05),ant=(.25,.12,.08),anttip=(.90,.58,.28)),
 'ash':dict(fur=(.42,.41,.42),pale=(.90,.86,.78),mask=(.10,.09,.11),iris=(.35,.42,.55),nose=(.12,.10,.11),ant=(.30,.27,.26),anttip=(.90,.84,.70)),
 'fern':dict(fur=(.20,.29,.23),pale=(.80,.84,.62),mask=(.03,.06,.05),iris=(.55,.60,.12),nose=(.05,.06,.05),ant=(.14,.18,.10),anttip=(.72,.82,.42)),
 'gold':dict(fur=(.62,.36,.13),pale=(.96,.86,.66),mask=(.16,.06,.03),iris=(.30,.55,.55),nose=(.16,.07,.05),ant=(.40,.18,.06),anttip=(1.,.80,.42)),
}
