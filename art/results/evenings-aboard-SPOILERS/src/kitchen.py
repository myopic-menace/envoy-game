# Things for the activities: a pot, a pan and a board seen from above, the tools for them, and three planets.
import sys; ARGV=sys.argv[:]; sys.argv=['x']
exec(open('keep.py').read().split('for k in which:')[0])
which=ARGV[1:]; TILT=math.radians(50); PX=300
def kstage(w=3.5,h=2.9,mid=-.12,samples=110):
    s=reset(samples,(int(w*PX),int(h*PX)),True,4); world((.60,.42,.36),.45); d=9
    c=cam((0,-d*math.cos(TILT),mid+d*math.sin(TILT)),(0,0,mid),ortho=max(w,h)); area((-3.2,-1.5,5),(0,0,0),2.0,480,(1,.80,.55)); area((3.8,1.5,3.5),(0,0,0),1.8,170,(1,.62,.42)); area((0,-5,2.5),(0,0,0),3,70,(.7,.7,1)); return s
def veg(n,rmax,z,cols,seed,size=(.07,.13),flat=.75):
    g=np.random.default_rng(seed); ms=[mat('v%d%d'%(seed,i),c,.42,sss=.2,noise=(9,tuple(x*.7 for x in c)),coat=.35) for i,c in enumerate(cols)]; pts=[]
    for _ in range(n*20):
        a,r=g.uniform(0,6.283),rmax*math.sqrt(g.random()); p=(r*math.cos(a),r*math.sin(a))
        if all(math.dist(p,q)>.15 for q in pts): pts.append(p)
        if len(pts)>=n: break
    for i,p in enumerate(pts):
        s=g.uniform(*size); o=box(ms[i%len(ms)],(p[0],p[1],z+g.uniform(-.02,.03)),(s*2,s*1.7,s*1.6*flat),.035,(g.uniform(-.4,.4),g.uniform(-.4,.4),g.uniform(0,3.1)))
def herbs(n,rmax,z,seed):
    g=np.random.default_rng(seed); m=mat('hb',(.12,.36,.08),.6,sss=.2)
    for _ in range(n): a,r=g.uniform(0,6.283),rmax*math.sqrt(g.random()); prim('uv_sphere',m,(r*math.cos(a),r*math.sin(a),z),(g.uniform(-.3,.3),g.uniform(-.3,.3),g.uniform(0,6)),(.055,.022,.008),radius=1,segments=12,ring_count=6)
def liquid(col,col2,z,r,bump=.02,seed=1,rough=.16):
    N=170; q=np.linspace(-r,r,N); X,Y=np.meshgrid(q,q,indexing='ij'); g=np.random.default_rng(seed); h=sum(np.sin(X*g.uniform(3,13)+Y*g.uniform(-13,13)+g.uniform(0,6))*1/(k+2) for k in range(7))*bump; R_=np.hypot(X,Y); h=h-.03*np.clip(R_/r-.8,0,1)
    t=np.clip(.5+h/bump*.45,0,1)[...,None]; C=np.array(col)*(1-t)+np.array(col2)*t; idx=-np.ones((N,N),int); k=R_<=r; idx[k]=np.arange(k.sum()); F=[(idx[i,j],idx[i+1,j],idx[i+1,j+1],idx[i,j+1]) for i in range(N-1) for j in range(N-1) if k[i,j]and k[i+1,j]and k[i+1,j+1]and k[i,j+1]]
    mesh('liq',np.c_[X[k],Y[k],z+h[k]],F,mat('liq',(.5,.2,.1),rough,attr='Col',coat=.8,sss=.15),True,C[k])
def bubbles(n,rmax,z,seed,col,r=(.03,.075)):
    g=np.random.default_rng(seed); m=mat('bub',col,.12,coat=1,sss=.3)
    for _ in range(n): a,q=g.uniform(0,6.283),rmax*math.sqrt(g.random()); s=g.uniform(*r); ball(m,(q*math.cos(a),q*math.sin(a),z),s,(1,1,.6))
def potbody():
    c=mat('cu',(.84,.36,.17),.26,metal=1,bump=(14,.22),noise=(3,(.70,.25,.11))); lathe(c,[(0,-1.15),(.70,-1.15),(.92,-1.0),(1.0,-.6),(1.0,-.05),(1.06,0),(1.06,.035),(.985,.035),(.955,-.05),(.95,-.6),(.85,-.95),(0,-1.05)],n=128)
    tor(mat('rim',(.95,.62,.32),.2,metal=1),(0,0,.03),1.03,.035)
    b=M['brass']()
    for sx in(-1,1): tube(b,[(sx*.98,-.30,-.22),(sx*1.28,-.26,-.16),(sx*1.42,0,-.12),(sx*1.28,.26,-.16),(sx*.98,.30,-.22)],.06); [ball(b,(sx*1.0,y,-.22),.09) for y in(-.30,.30)]
R1,R2,R3=(.55,.10,.16),(.80,.36,.08),(.70,.58,.30)
def pot_stir(): kstage(); potbody(); liquid((.50,.17,.045),(.74,.33,.08),-.14,.965,.022,2); veg(26,.80,-.13,[R1,R2,R3],3); bubbles(16,.85,-.13,4,(.80,.42,.14)); herbs(10,.8,-.10,5)
def pot_skim():
    kstage(); potbody(); liquid((.52,.18,.05),(.70,.30,.08),-.13,.965,.016,6); veg(12,.80,-.14,[R1,R2,R3],7); g=np.random.default_rng(3); m=mat('foam',(.92,.80,.60),.5,sss=.4)
    for cx,cy,n,s in((-.45,-.25,60,.17),(.35,.18,70,.19),(.10,-.55,46,.14),(-.18,.42,46,.14),(.62,-.22,30,.11)):
        for _ in range(n): r=g.uniform(.022,.062); ball(m,(cx+g.normal(0,s),cy+g.normal(0,s*.7),-.115),r,(1,1,.6))
def pot_taste(): kstage(); potbody(); liquid((.36,.085,.03),(.62,.22,.055),-.13,.965,.02,8); veg(24,.82,-.12,[R1,R2,R3],9); herbs(46,.86,-.085,10); bubbles(9,.8,-.13,11,(.66,.28,.09))
def pan():
    kstage(); ir=mat('iron',(.035,.033,.038),.42,metal=.7,bump=(30,.2)); lathe(ir,[(0,-.20),(.88,-.20),(1.02,.0),(1.06,.035),(1.0,.045),(.97,.0),(.86,-.135),(0,-.135)],n=128); tube(ir,[(.92,.55,-.02),(1.25,.80,.08),(1.62,1.08,.13)],.085)
    liquid((.40,.20,.05),(.58,.34,.09),-.12,.86,.006,12,.07); veg(34,.74,-.05,[(.42,.10,.09),(.50,.22,.05),(.36,.15,.05)],13,(.075,.115)); bubbles(60,.82,-.11,14,(.80,.62,.30),(.010,.026))
def board():
    kstage(); w=mat('bw',(.50,.29,.13),.55,noise=(3,(.38,.20,.08)),bump=(26,.18),coat=.15); cyl(w,(0,0,-.10),1.08,.18,bev=.05,v=128); tor(mat('gr',(.30,.16,.07),.7),(0,0,-.012),.95,.014)
    f=F((-.95,-.45,-.05),(.35,.65,.65),150); f.add(f.cap((-.55,.22,.20),(-.12,.10,.20),.26,.23),.02); f.add(f.ell((-.72,.24,.22),(.20,.23,.22)),.12); x,y,z=f.P[...,0],f.P[...,1],f.P[...,2]; f.d=f.d+.014*np.sin(x*17+3*np.sin(y*9))+.010*np.sin(z*31+y*13); f.d=np.maximum(f.d,x-(.02)-.0*y); f.mesh('root',mat('rt',(.34,.07,.11),.6,noise=(11,(.46,.16,.12)),bump=(26,.5)))
    cut=mat('ct',(.74,.15,.22),.35,noise=(4,(.86,.36,.30)),coat=.4,sss=.3); prim('cylinder',cut,(.028,.105,.20),(0,math.pi/2,0),(1,1,1),radius=.222,depth=.02,vertices=48)
    for k,(x,y,a) in enumerate(((.24,.10,.25),(.38,.05,.42),(.54,.02,.60),(.70,-.08,1.2),(.52,-.34,1.35),(.22,-.42,1.42),(-.08,-.40,1.45),(-.36,-.42,1.40))): prim('cylinder',cut,(x,y,.045+.12*math.cos(a)*.9),(0,math.pi/2-a,.2*k),(1,1,1),.015,radius=.20,depth=.055,vertices=40)
    g=np.random.default_rng(8)
    for _ in range(26): a,r=g.uniform(0,6.28),g.uniform(.45,.92); box(cut,(r*math.cos(a)*.9+.1,r*math.sin(a)*.7-.15,.02),(.05,.045,.035),.008,(0,0,g.uniform(0,3)))
def tool(fn,w=1.7,h=2.6):
    kstage(w,h,.55,90); fn()
wo=lambda:mat('wo',(.58,.34,.16),.6,noise=(5,(.44,.23,.09)),bump=(30,.15))
# tools stand up out of the food, tip at the origin, leaning away
def t_knife():
    def f():
        s=M['steel'](); V=[(0,-.0,0),(.0,.0,0)]; P=[(-.42,0,.10),(-.30,0,.0),(.28,0,.02),(.34,0,.24),(-.44,0,.26)]; v=[(x,y,z) for y in(-.012,.012) for x,_,z in P]; n=5; Fc=[tuple(range(n))[::-1],tuple(range(n,2*n))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)]; mesh('b',v,Fc,s,False); tube(wo(),[(.33,0,.17),(.52,0,.21),(.80,0,.26)],.065); ball(wo(),(.80,0,.26),.064); 
    tool(f,2.4,1.6)
def t_spoon(): tool(lambda:(lambda w:(tube(w,[(0,0,.10),(.10,.10,.7),(.28,.22,1.65)],.055),ball(w,(.28,.22,1.65),.055)))(wo()))
def t_skimmer():
    def f():
        s=M['steel'](); tor(s,(0,0,.05),.26,.028); m=mat('sv',(.62,.64,.68),.35,metal=1); cyl(m,(0,0,.035),.25,.014)
        d=M['dark']()
        for i in range(-3,4):
            for j in range(-3,4):
                if i*i+j*j<10: cyl(d,(i*.07,j*.07,.045),.018,.012,v=16)
        tube(s,[(.14,.16,.09),(.22,.24,.6),(.36,.34,1.6)],.028); w=wo(); tube(w,[(.31,.30,1.25),(.38,.36,1.75)],.055); ball(w,(.38,.36,1.75),.055)
    tool(f)
def t_ladle():
    def f():
        w=M['copper'](); g=F((-.4,-.4,-.15),(.4,.4,.35),120); a=g.ell((0,0,.12),(.25,.25,.20)); g.add(a,.01); g.cut(g.ell((0,0,.16),(.215,.215,.18)),.01); g.d=np.maximum(g.d,g.P[...,2]-.17); g.mesh('l',w); cyl(mat('st',(.52,.16,.05),.15,coat=1),(0,0,.11),.20,.02); tube(w,[(.18,.12,.16),(.24,.20,.7),(.34,.30,1.6),(.28,.26,1.72)],.032); ball(w,(.28,.26,1.72),.04)
    tool(f)
def t_salt():
    def f():
        lathe(M['clay'](),[(0,0),(.20,0),(.34,.14),(.36,.28),(.31,.28),(.28,.16),(0,.10)]); g=F((-.35,-.35,.0),(.35,.35,.5),90); g.add(g.ell((0,0,.18),(.27,.27,.16)),.01); g.d=g.d+.01*np.sin(g.P[...,0]*40)*np.sin(g.P[...,1]*37); g.mesh('s',mat('sa',(.95,.93,.90),.8,sss=.4,bump=(90,.6)))
    tool(f,1.2,1.0)
def planet(kind):
    s=reset(96,(900,900),True,4); world((.10,.14,.25),.10); cam((0,-10,0),(0,0,0),ortho=2.16); area((-6,-4.5,5),(0,0,0),1.2,900,(1,.94,.86)); area((6,3,-2),(0,0,0),2,160,(.4,.55,1))
    m=bpy.data.materials.new('p'); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']; b.inputs['Roughness'].default_value=.85; L=nt.links.new; tc=nt.nodes.new('ShaderNodeTexCoord'); mp=nt.nodes.new('ShaderNodeMapping'); L(tc.outputs['Object'],mp.inputs[0])
    n=nt.nodes.new('ShaderNodeTexNoise'); n.inputs['Detail'].default_value=12; L(mp.outputs[0],n.inputs['Vector']); r=nt.nodes.new('ShaderNodeValToRGB'); e=r.color_ramp.elements; L(n.outputs[0],r.inputs[0]); L(r.outputs[0],b.inputs['Base Color'])
    def ramp(L_):
        e[0].position,e[0].color=L_[0][0],(*L_[0][1],1); e[1].position,e[1].color=L_[-1][0],(*L_[-1][1],1)
        for p,c in L_[1:-1]: x=r.color_ramp.elements.new(p); x.color=(*c,1)
    if kind=='giant': mp.inputs['Scale'].default_value=(.35,.35,5.2); mp.inputs['Rotation'].default_value=(.22,.30,0); n.inputs['Scale'].default_value=1.3; n.inputs['Distortion'].default_value=.45; ramp([(.30,(.30,.10,.10)),(.42,(.62,.28,.16)),(.50,(.86,.62,.40)),(.58,(.70,.34,.20)),(.70,(.95,.80,.62))])
    if kind=='sea': n.inputs['Scale'].default_value=1.7; ramp([(.40,(.015,.08,.20)),(.52,(.03,.22,.34)),(.545,(.38,.36,.18)),(.60,(.10,.26,.10)),(.72,(.32,.28,.20))]); b.inputs['Roughness'].default_value=.6
    if kind=='ice': n.inputs['Scale'].default_value=2.2; n.inputs['Distortion'].default_value=1.2; ramp([(.32,(.20,.30,.42)),(.46,(.50,.64,.74)),(.52,(.30,.42,.56)),(.60,(.78,.86,.92)),(.75,(.95,.97,1))])
    u=nt.nodes.new('ShaderNodeBump'); u.inputs['Strength'].default_value=.25 if kind!='giant' else .05; L(n.outputs[0],u.inputs['Height']); L(u.outputs[0],b.inputs['Normal']); o=prim('uv_sphere',m,(0,0,0),(0,0,0),(1,1,1),radius=1,segments=128,ring_count=64)
    if kind=='sea':
        cl=mat('cl',(1,1,1),.9); nt=cl.node_tree; b=nt.nodes['Principled BSDF']; tc=nt.nodes.new('ShaderNodeTexCoord'); mp=nt.nodes.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value=(1,1,2.4); n=nt.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=2.1; n.inputs['Detail'].default_value=12; n.inputs['Distortion'].default_value=.9; q=nt.nodes.new('ShaderNodeMapRange'); q.inputs[1].default_value=.52; q.inputs[2].default_value=.72; L=nt.links.new; L(tc.outputs['Object'],mp.inputs[0]); L(mp.outputs[0],n.inputs['Vector']); L(n.outputs[0],q.inputs[0]); L(q.outputs[0],b.inputs['Alpha']); prim('uv_sphere',cl,(0,0,0),(0,0,0),(1,1,1),radius=1.012,segments=128,ring_count=64)
def p_giant(): planet('giant')
def p_sea(): planet('sea')
def p_ice(): planet('ice')
for k in which: globals()[k](); render('/tmp/work/keep/%s.png'%k); print('OK',k)
