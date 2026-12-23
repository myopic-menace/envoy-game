import bpy, numpy as np, math, os
from skimage import measure
from scipy.ndimage import gaussian_filter
rng=np.random.default_rng(7)
def reset(samples=48,res=(704,704),transparent=False,threads=4):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.samples=samples; s.cycles.use_denoising=True
    s.cycles.max_bounces=5; s.render.threads_mode='FIXED'; s.render.threads=threads
    s.render.resolution_x,s.render.resolution_y=res; s.render.film_transparent=transparent
    s.view_settings.view_transform='AgX'; s.view_settings.look='AgX - Punchy'
    w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True
    return s
def world(col,strength):
    b=bpy.context.scene.world.node_tree.nodes['Background']; b.inputs[0].default_value=(*col,1); b.inputs[1].default_value=strength
def sm(a,b,k):  # smooth union
    h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def ss(a,b,k): # smooth subtract b from a
    return -sm(-a,b,k)
class F:
    def __init__(s,lo,hi,n):
        s.lo=np.array(lo,float); s.hi=np.array(hi,float); L=s.hi-s.lo; s.h=L.max()/n
        d=[int(x/s.h)+1 for x in L]; s.P=np.stack(np.meshgrid(*[s.lo[i]+np.arange(d[i])*s.h for i in range(3)],indexing='ij'),-1).astype(np.float32)
        s.d=np.full(d,1e3,np.float32)
    def ell(s,c,r,rot=None):
        p=s.P-np.array(c,np.float32)
        if rot is not None: p=p@np.array(rot,np.float32)
        r=np.array(r,np.float32); k0=np.linalg.norm(p/r,axis=-1); k1=np.linalg.norm(p/r**2,axis=-1)+1e-9
        return k0*(k0-1)/k1
    def cap(s,a,b,ra,rb=None):
        rb=ra if rb is None else rb; a=np.array(a,np.float32);b=np.array(b,np.float32); ba=b-a
        t=np.clip(((s.P-a)@ba)/(ba@ba),0,1); return np.linalg.norm(s.P-a-t[...,None]*ba,axis=-1)-(ra+(rb-ra)*t)
    def add(s,o,k=.08): s.d=sm(s.d,o,k); return s
    def cut(s,o,k=.05): s.d=ss(s.d,o,k); return s
    def mesh(s,name,mat):
        v,f,_,_=measure.marching_cubes(s.d,0); return mesh(name,v*s.h+s.lo,f[:,::-1],mat)
def mesh(name,v,f,mat,smooth=True,colors=None):
    m=bpy.data.meshes.new(name); m.from_pydata(np.asarray(v).tolist(),[],np.asarray(f).tolist() if not isinstance(f,list) else f); m.update()
    if smooth: m.shade_smooth()
    if colors is not None:
        a=m.attributes.new('Col','FLOAT_COLOR','POINT'); a.data.foreach_set('color',np.c_[colors,np.ones(len(colors))].astype(np.float32).ravel())
    o=bpy.data.objects.new(name,m); bpy.context.collection.objects.link(o); m.materials.append(mat); return o
def mat(name,col=(.5,.5,.5),rough=.7,sss=0,metal=0,attr=None,emit=0,emitcol=None,sheen=0,bump=None,coat=0,tex=None,noise=None,alpha=None,trans=0):
    m=bpy.data.materials.new(name); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']; I=b.inputs
    I['Base Color'].default_value=(*col,1); I['Roughness'].default_value=rough; I['Metallic'].default_value=metal
    if sss: I['Subsurface Weight'].default_value=sss; I['Subsurface Radius'].default_value=(.12,.06,.04); I['Subsurface Scale'].default_value=.3
    if emit: I['Emission Color'].default_value=(*(emitcol or col),1); I['Emission Strength'].default_value=emit
    if sheen: I['Sheen Weight'].default_value=sheen
    if coat: I['Coat Weight'].default_value=coat
    if trans: I['Transmission Weight'].default_value=trans
    if attr:
        a=nt.nodes.new('ShaderNodeAttribute'); a.attribute_name=attr; nt.links.new(a.outputs['Color'],I['Base Color'])
    if tex:
        t=nt.nodes.new('ShaderNodeTexImage'); t.image=tex if not isinstance(tex,str) else bpy.data.images.load(tex); nt.links.new(t.outputs['Color'],I['Base Color'])
    if noise: # (scale, colB, detail)
        n=nt.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=noise[0]; n.inputs['Detail'].default_value=8
        mx=nt.nodes.new('ShaderNodeMix'); mx.data_type='RGBA'; mx.inputs[6].default_value=(*col,1); mx.inputs[7].default_value=(*noise[1],1)
        r=nt.nodes.new('ShaderNodeMapRange'); r.inputs[1].default_value=.35; r.inputs[2].default_value=.65
        tc=nt.nodes.new('ShaderNodeTexCoord'); nt.links.new(tc.outputs['Object'],n.inputs['Vector'])
        nt.links.new(n.outputs[0],r.inputs[0]); nt.links.new(r.outputs[0],mx.inputs[0]); nt.links.new(mx.outputs[2],I['Base Color'])
    if bump: # (scale,strength)
        n=nt.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=bump[0]; n.inputs['Detail'].default_value=10
        u=nt.nodes.new('ShaderNodeBump'); u.inputs['Strength'].default_value=bump[1]; u.inputs['Distance'].default_value=.02
        tc=nt.nodes.new('ShaderNodeTexCoord'); nt.links.new(tc.outputs['Object'],n.inputs['Vector'])
        nt.links.new(n.outputs[0],u.inputs['Height']); nt.links.new(u.outputs[0],I['Normal'])
    return m
def hair_mat(name='hair',rough=.55):
    m=bpy.data.materials.new(name); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']
    a=nt.nodes.new('ShaderNodeAttribute'); a.attribute_name='Col'; nt.links.new(a.outputs['Color'],b.inputs['Base Color'])
    b.inputs['Roughness'].default_value=rough; b.inputs['Sheen Weight'].default_value=.25; b.inputs['Specular IOR Level'].default_value=.25
    return m
def strands(name,pts,rad,cols,mt):
    """pts (N,K,3); rad (K,) or (N,K); cols (N,3) or (N,K,3)"""
    N,K,_=pts.shape; c=bpy.data.hair_curves.new(name); c.add_curves([K]*N)
    c.attributes['position'].data.foreach_set('vector',pts.astype(np.float32).ravel())
    r=np.broadcast_to(rad,(N,K)).astype(np.float32); a=c.attributes.get('radius') or c.attributes.new('radius','FLOAT','POINT'); a.data.foreach_set('value',r.ravel())
    cc=cols if cols.ndim==3 else np.repeat(cols[:,None],K,1)
    a=c.attributes.new('Col','FLOAT_COLOR','POINT'); a.data.foreach_set('color',np.concatenate([cc,np.ones((N,K,1))],-1).astype(np.float32).ravel())
    o=bpy.data.objects.new(name,c); bpy.context.collection.objects.link(o); c.materials.append(mt); return o
def sample(o,n):
    m=o.data; V=np.array([v.co for v in m.vertices]); T=np.array([p.vertices[:3] for p in m.polygons]); A=V[T]
    cr=np.cross(A[:,1]-A[:,0],A[:,2]-A[:,0]); ar=np.linalg.norm(cr,axis=1); i=rng.choice(len(T),n,p=ar/ar.sum())
    u,v=rng.random((2,n)); q=u+v>1; u[q]=1-u[q]; v[q]=1-v[q]
    N=np.array([v.normal for v in m.vertices]); w=1-u-v; X=A[i]
    P=X[:,0]*w[:,None]+X[:,1]*u[:,None]+X[:,2]*v[:,None]; NN=N[T[i]]; Q=NN[:,0]*w[:,None]+NN[:,1]*u[:,None]+NN[:,2]*v[:,None]
    return P,Q/np.linalg.norm(Q,axis=1,keepdims=True)
def nrm(a): return a/(np.linalg.norm(a,axis=-1,keepdims=True)+1e-9)
def fur(o,n,length,flow,cols,mt,lift=.35,K=6,rad=.004,clump=.35,droop=.0,jit=.18,name='fur'):
    """length(P)->N, flow(P,N)->dir, cols(P)->N3"""
    P,N=sample(o,n); L=length(P); k=L>1e-3; P,N,L=P[k],N[k],L[k]; f=flow(P,N); f=nrm(f-(f*N).sum(1,keepdims=True)*N)
    d=nrm(f*(1-lift)+N*lift+rng.normal(0,jit,P.shape))
    L=L*rng.uniform(.65,1.15,len(L)); t=np.linspace(0,1,K)
    pts=P[:,None]+d[:,None]*(t[None,:,None]*L[:,None,None])
    pts=pts+(f[:,None]*(t[None,:,None]**2)*L[:,None,None]*.35); pts[...,2]-=droop*(t**2)*L[:,None]
    # clump: pull tips toward random guides
    from scipy.spatial import cKDTree
    g=rng.choice(len(P),max(8,len(P)//40),replace=False); _,j=cKDTree(P[g]).query(P); G=pts[g][j]
    pts=pts*(1-clump*(t[None,:,None]**1.2))+G*(clump*(t[None,:,None]**1.2))
    c=cols(P)*rng.uniform(.82,1.12,(len(P),1)); r=rad*(1-t)**.6+rad*.08
    cc=c[:,None]*(.62+.5*t[None,:,None]); return strands(name,pts,r,np.clip(cc,0,1),mt)
def look(o,t):
    from mathutils import Vector
    o.rotation_euler=(Vector(t)-o.location).to_track_quat('-Z','Y').to_euler()
def cam(loc,tgt,lens=85,ortho=None,shift=(0,0)):
    c=bpy.data.cameras.new('c'); o=bpy.data.objects.new('c',c); bpy.context.collection.objects.link(o); o.location=loc; look(o,tgt)
    c.lens=lens; c.shift_x,c.shift_y=shift
    if ortho: c.type='ORTHO'; c.ortho_scale=ortho
    bpy.context.scene.camera=o; return o
def area(loc,tgt,size,power,col=(1,1,1)):
    l=bpy.data.lights.new('l','AREA'); l.shape='DISK'; l.size=size; l.energy=power; l.color=col; o=bpy.data.objects.new('l',l); bpy.context.collection.objects.link(o); o.location=loc; look(o,tgt); return o
def point(loc,power,col,r=.05):
    l=bpy.data.lights.new('p','POINT'); l.energy=power; l.color=col; l.shadow_soft_size=r; o=bpy.data.objects.new('p',l); bpy.context.collection.objects.link(o); o.location=loc; o.visible_camera=False; o.visible_glossy=False; return o
def render(path):
    s=bpy.context.scene; s.render.filepath=path; s.render.image_settings.file_format='PNG'; bpy.ops.render.render(write_still=True)
