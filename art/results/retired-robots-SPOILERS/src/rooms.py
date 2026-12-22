import sys; sys.path.insert(0,'/tmp/work/art3d')
from ship import *
PIT=math.radians(54); SN,CS=math.sin(PIT),math.cos(PIT)
def Y(ty,z=0): return (8-ty-z*CS)/SN
def X(tx): return tx-12
R_=np.random.default_rng(21)
def box(c,s,m,rz=0,bev=.04,name='box'):
    bpy.ops.mesh.primitive_cube_add(size=1,location=c,rotation=(0,0,rz)); o=bpy.context.object; o.scale=s; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if bev: b=o.modifiers.new('b','BEVEL'); b.width=bev; b.segments=3
    o.data.shade_smooth(); 
    e=o.modifiers.new('n','WEIGHTED_NORMAL'); o.data.materials.append(m); o.name=name; return o
def M_():
    d={}; d['wood']=mat('wood',(.22,.105,.06),.55,noise=(1.4,(.12,.055,.035)),bump=(9,.25),coat=.15)
    d['wood2']=mat('wood2',(.34,.18,.09),.5,noise=(2,(.2,.10,.05)),bump=(12,.25),coat=.2); d['dark']=mat('dark',(.045,.03,.045),.8,bump=(20,.3))
    d['brass']=mat('brass',(.62,.40,.16),.32,metal=1,bump=(30,.15)); d['wall']=mat('wall',(.20,.12,.20),.75,noise=(1.2,(.12,.075,.15)),bump=(16,.35))
    d['cream']=mat('cream',(.72,.56,.38),.8,bump=(40,.5)); d['iron']=mat('iron',(.12,.12,.14),.5,metal=.8,bump=(20,.3)); return d
def shell(m,topdoor=True,botdoor=True,ribs=13):
    x0,x1=X(.8),X(23.2); yb=Y(5.6); yf=Y(14.6)
    # planks across
    y=yb; i=0
    while y>yf-.02:
        w=.52; x=x0+ (i%2)*-1.4
        while x<x1:
            L=R_.uniform(2.6,4.2); a=max(x,x0); b=min(x+L,x1)
            if b-a>.1:
                t=R_.uniform(.75,1.25); pm=PL[R_.integers(0,len(PL))]; box(((a+b)/2,y-w/2,-.1),(b-a-.025,w-.025,.2),pm,bev=.015)
            x+=L
        y-=w; i+=1
    if botdoor: box((0,(yf+Y(16.3))/2,-.12),(2.2,yf-Y(16.3),.2),m['wood2'],bev=.02)
    H=(5.6-.75)/CS
    box((0,yb+.2,H/2),(x1-x0,.35,H),m['wall'],bev=0)
    for x in np.linspace(x0+.15,x1-.15,ribs):
        if topdoor and abs(x)<1.2: continue
        k=np.linspace(0,1,24); tube([(x,yb-.02-.16*math.sin(q*math.pi*.5)-(.55*q**5),H*q) for q in k],.10,m['wood2']); tube([(x,yb-.13-.16*math.sin(q*math.pi*.5)-(.55*q**5),H*q) for q in k],.028,m['brass'])
    box((0,yb-.02,.12),(x1-x0,.16,.28),m['wood2']); box((0,yb-.30,H-.02),(x1-x0+.3,.8,.22),m['wood2']); box((0,yb-.72,H-.02),(x1-x0+.3,.06,.10),m['brass'],bev=.01)
    for s in(-1,1): 
        box((s*(x1+.12),(yb+yf)/2,.12),(.24,yb-yf+.6,.5),m['wood2']); box((s*(x1+.0),(yb+yf)/2,.38),(.05,yb-yf+.4,.05),m['brass'],bev=.01)
    if botdoor:
        for s in(-1,1): L=x1-1.1; box((s*(1.1+L/2),yf-.12,.12),(L+.2,.24,.5),m['wood2']); box((s*(1.1+L/2),yf-.02,.38),(L,.05,.05),m['brass'],bev=.01)
        for s in(-1,1): box((s*1.2,(yf+Y(16.4))/2,.05),(.16,yf-Y(16.4),.35),m['wood2'])
    else: box((0,yf-.12,.12),(x1*2+.2,.24,.5),m['wood2']); box((0,yf-.02,.38),(x1*2,.05,.05),m['brass'],bev=.01)
    if topdoor:
        box((0,yb-.05,1.75),(2.1,.2,3.5),m['dark'],bev=0); t=np.linspace(0,np.pi,30); tube([(1.12,yb-.18,0)]+[(1.12*np.cos(a),yb-.18,2.5+1.15*np.sin(a)) for a in t]+[(-1.12,yb-.18,0)],.13,m['wood2'])
        tube([(1.0,yb-.27,0)]+[(1.0*np.cos(a),yb-.27,2.5+1.02*np.sin(a)) for a in t]+[(-1.0,yb-.27,0)],.03,m['brass'])
        for s in(-1,1):  # two-leaf door like folded wings
            P=[(s*.03,yb-.17,.03),(s*.96,yb-.17,.03),(s*.96,yb-.17,2.5)]+[(s*.96*np.cos(a),yb-.17,2.5+.98*np.sin(a)) for a in np.linspace(.1,np.pi/2-.03,14)]+[]
            o=mesh('leaf',P,[list(range(len(P)))],mat('leaf',(.36,.16,.10),.5,coat=.3,noise=(3,(.22,.09,.06)))); o.modifiers.new('s','SOLIDIFY').thickness=.06
            for r_ in(.35,.6,.85): tube([(s*(.05+r_*.9*np.cos(a)),yb-.23,.4+r_*2.6*np.sin(a)) for a in np.linspace(0,np.pi/2,20)],.02,m['brass'])
    return yb,yf,H
def lamp(x,ty,z,m,power=130,col=(1,.60,.28)):
    power*=2.6; ty=5.2 if ty>5.2 else ty; z=4.6; dy=-1.3
    y0=Y(5.6)+dy; tube([(x,y0,z+.45),(x,y0,z+4)],.018,m['brass']); sh=[(.05,.50),(.12,.46),(.34,.16),(.46,-.02),(.43,-.02),(.10,.40)]
    lathe(sh,(x,y0,z),mat('shade',(.30,.13,.10),.6,coat=.2)); point((x,y0,z-.05),power,col,.7)
def porthole(x,z,r,yb,m,bg):
    a=np.linspace(0,2*np.pi,49)[:-1]; V=[(x+r*np.cos(t),yb-.10-.0,z+r*np.sin(t)/.62) for t in a]; mm=mat('port',(0,0,0),.1); nt=mm.node_tree; b=nt.nodes['Principled BSDF']; t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(bg); nt.links.new(t.outputs[0],b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=1.1
    o=mesh('port',V,[list(range(48))],mm,smooth=False); uv=o.data.uv_layers.new(name='UV'); 
    for l in o.data.loops: 
        p=V[l.vertex_index]; uv.data[l.index].uv=((p[0]-x)/r*.5+.5,(p[2]-z)*.62/r*.5+.5)
    c=[(x+(r+.05)*np.cos(t),yb-.15,z+(r+.05)*np.sin(t)/.62) for t in np.linspace(0,2*np.pi,50)]; tube(c,.13,m['wood2']); tube([(p[0],p[1]-.11,p[2]) for p in c],.035,m['brass'])
def rjar(c,s):
    col=[(.42,.17,.09),(.55,.40,.24),(.20,.12,.10),(.62,.55,.46),(.30,.22,.28)][R_.integers(0,5)]; gl=[(.09,.20,.24),(.30,.12,.07),(.55,.42,.16),(.10,.16,.34),(.12,.28,.18),(.5,.2,.25)][R_.integers(0,6)]
    p=np.array(JAR); p[:,0]*=R_.uniform(.75,1.2); p[:,1]*=R_.uniform(.8,1.25); p[:,1]-=p[:,1].min(); lathe(p,c,mat('j',col,.5,noise=(5,tuple(np.array(col)*.6)),bump=(30,.3)),scale=s)
    k=np.interp([.32,.42,.52],[0,1],[0,1]); top=p[:,1].max(); rr=lambda z: np.interp(z,p[:8,1],p[:8,0]); zs=np.linspace(top*.30,top*.5,4); lathe([(rr(z)+.012,z) for z in zs],c,mat('g',gl,.2,coat=.5),scale=s)
def shelf(x0,x1,yb,zs,m,sc=1.35,gap=.62):
    for z in zs:
        box(((x0+x1)/2,yb-.42,z),(x1-x0,.75,.09),m['wood2']); tube([(x0,yb-.80,z+.22),(x1,yb-.80,z+.22)],.02,m['brass'])
        x=x0+.38
        while x<x1-.25: rjar((x,yb-.42,z+.05),sc*R_.uniform(.8,1.1)); x+=gap*R_.uniform(.9,1.15)
    for x in(x0,x1): box((x,yb-.42,zs[-1]/2+.45),(.10,.75,zs[-1]+1.1),m['wood2'])
def hanging(x,w,z1,z0,yb,who):
    tp=f'/tmp/work/wing_{who}.png'; nu,nv=60,40; U,V=np.meshgrid(np.linspace(0,1,nu),np.linspace(0,1,nv)); P=np.stack([x-w/2+U*w,yb-.30-.07*np.sin(U*19)*(.3+V),z1-(z1-z0)*V-.12*np.abs(np.sin(U*np.pi*3))*(V>.97)],-1).reshape(-1,3)
    o=mesh('hang',P,[(j*nu+i,j*nu+i+1,(j+1)*nu+i+1,(j+1)*nu+i) for j in range(nv-1) for i in range(nu-1)],mat('hang',(1,1,1),.9,tex=tp,sheen=.4)); uv=o.data.uv_layers.new(name='UV'); Lp=np.zeros(len(o.data.loops),int); o.data.loops.foreach_get('vertex_index',Lp)
    uv.data.foreach_set('uv',np.stack([U,1-V],-1).reshape(-1,2)[Lp].astype(np.float32).ravel())
def stool(x,ty,m,rz=0): y=Y(ty); lathe([(0,.62),(.30,.62),(.33,.56),(.30,.50),(.12,.46),(.10,.12),(.24,.0),(0,0)],(x,y,0),m['wood2']); lathe([(0,.70),(.26,.69),(.29,.63),(.26,.60)],(x,y,0),mat('cush',[(.35,.10,.12),(.10,.20,.24),(.45,.30,.10)][R_.integers(0,3)],.9,bump=(30,.5)))
def cam_room(S,out,W=1152):
    s=bpy.context.scene; s.render.resolution_x=W; s.render.resolution_y=W*2//3
    d=30; cam((0,-d*CS,d*SN),(0,0,0),50,ortho=24); s.render.film_transparent=True; s.view_settings.exposure=.6; world((.26,.22,.36),.5)
    area((-7,-9,16),(0,0,0),9,1900,(1,.80,.66)); area((0,-14,9),(0,Y(5.6),4),8,900,(1,.76,.62)); render(out)
    im=Image.open(out).convert('RGBA'); B=Image.new('RGBA',im.size,(10,9,22,255)); B.alpha_composite(im); B.convert('RGB').save(out)
def common(S):
    global PL; reset(S,(1152,768)); m=M_(); PL=[mat('pl%d'%i,tuple(np.array((.34,.19,.12))*k),.42,noise=(3,tuple(np.array((.34,.19,.12))*k*.7)),bump=(14,.18),coat=.2) for i,k in enumerate((.8,.95,1.1,1.25))]
    bg='/tmp/work/_port.png'
    if not os.path.exists(bg): Image.fromarray(stars_bg(400,400,4,[(10,16,52),(34,52,130),(92,84,190),(210,150,200)]).astype(np.uint8)).save(bg)
    return m,bg
def room_lead(S,out):
    m,bg=common(S); yb,yf,H=shell(m)
    shelf(X(1.5),X(7.0),yb,[.9,2.15,3.4],m); porthole(X(8.6),3.2,.72,yb,m,bg); porthole(X(15.4),3.2,.72,yb,m,bg); hanging(X(18.2),2.3,6.4,1.0,yb,'ash'); 
    # peg board: nine pegs and an empty tenth
    box((X(21.4),yb-.25,2.9),(2.6,.14,2.4),m['wood2'])
    for i in range(10):
        x=X(21.4)-.95+(i%5)*.475; z=3.45-(i//5)*1.1; lathe([(0,.0),(.07,.0),(.07,.05),(0,.05)],(x,yb-.36,z),m['brass']) if i==9 else (tube([(x,yb-.3,z),(x,yb-.62,z+.05)],.05,m['brass']),lathe([(0,.10),(.10,.07),(.12,0),(.10,-.07),(0,-.10)],(x,yb-.66,z+.05),mat('bead',[(.6,.2,.1),(.1,.3,.35),(.7,.5,.2)][i%3],.3,coat=.6)))
    # cable coils right front
    cab=mat('cab',(.42,.30,.17),.9,bump=(45,.8))
    for cx,ct,n in((X(20.8),12.2,6),(X(18.7),12.9,3)):
        for k in range(n): t=np.linspace(0,2*np.pi,60); r=1.05-.03*k if n>4 else .72; tube([(cx+r*np.cos(a),Y(ct)+r*np.sin(a),.12+.19*k) for a in t],.10,cab)
    # trunks left front
    for (tx,ty,w,h,rz) in((2.6,11.6,1.9,.9,.08),(2.3,13.2,1.5,.7,-.1),(4.4,13.1,1.2,.8,.15)):
        box((X(tx),Y(ty),h/2),(w,.95,h),m['wood'],rz); box((X(tx),Y(ty),h*.98),(w+.06,1.0,.10),m['wood2'],rz)
        for q in(-.32,.32): box((X(tx)+q*w,Y(ty)+q*w*rz,h/2),(.10,1.02,h+.06),m['brass'],rz,.01)
    stool(X(7.4),8.0,m); stool(X(17),8.2,m)
    for x in(7.9,16.4): lamp(X(x),9.4,3.6,m,170)
    for i in range(9): # woven ring rug
        r1=2.35-.26*i; col=[(.24,.07,.09),(.50,.33,.20),(.24,.07,.09),(.07,.14,.18),(.07,.14,.18),(.50,.33,.20),(.24,.07,.09),(.40,.21,.08),(.07,.14,.18)][i]
        lathe([(0,.012+.004*i),(r1,.012+.004*i),(r1+.01,0)],(0,Y(11.0),0),mat('rug',col,.95,noise=(9,tuple(np.array(col)*.7)),bump=(40,.8)),n=72)
    cam_room(S,out)
def room_table(S,out):
    m,bg=common(S); yb,yf,H=shell(m)
    hanging(X(5.2),5.6,6.6,.9,yb,'dusk'); porthole(X(18.6),3.4,1.05,yb,m,bg)
    # garden cloth: rings
    rg=mat('rgold',(.80,.58,.25),.6)
    for r,c in((1.65,0),(1.25,0),(.85,0),(.45,0)): tube([(X(5.2)+r*np.cos(a),yb-.42,3.9+r*np.sin(a)) for a in np.linspace(0,2*np.pi,60)],.035,rg)
    lathe([(0,.1),(.2,.08),(.24,0),(.2,-.08),(0,-.1)],(X(5.2),yb-.42,3.9),m['dark'])
    # lamp turned to the wall, unlit, on sill
    box((X(18.6),yb-.40,1.95),(2.8,.55,.12),m['wood2']); lathe([(0,0),(.22,0),(.24,.08),(.08,.12),(.08,.2),(.26,.28),(.30,.62),(.18,.86),(.05,.92),(0,.92)],(X(18.6),yb-.42,2.0),m['iron'])
    # hearth right
    box((X(22),yb-.65,1.1),(2.0,1.3,2.2),mat('clayh',(.40,.22,.15),.85,bump=(10,.6))); box((X(22),yb-1.28,.75),(1.1,.12,.95),m['dark'],bev=.12); fire=mat('fire',(1,.35,.08),emit=9,emitcol=(1,.32,.06)); 
    for q in(-.25,0,.25): lathe([(0,.0),(.13,.06),(.10,.28),(0,.5)],(X(22)+q,yb-1.36,.36),fire)
    lathe([(0,0),(.35,0),(.48,.2),(.45,.5),(.36,.62),(.40,.66)],(X(22),yb-.65,2.2),m['iron']); point((X(22),yb-2.0,.9),110,(1,.42,.15),.2)
    shelf(X(8.6),X(10.4),yb,[1.0,2.4],m,1.0,.5) ; hanging(X(14.6),1.5,6.0,1.6,yb,'fern')
    # the long table
    tx0,tx1=X(4.6),X(19.4); ty=10.4; yt=Y(ty,1.0); box(((tx0+tx1)/2,yt,1.0),(tx1-tx0,1.75,.16),m['wood2'],bev=.07); box(((tx0+tx1)/2,yt,1.09),(tx1-tx0-1.2,.75,.02),mat('run',(.62,.46,.30),.95,bump=(50,.6)),bev=.0)
    for x in(tx0+.9,0,tx1-.9): box((x,yt,.45),(.28,1.1,.9),m['wood'])
    cup=[(0,.02),(.10,.02),(.12,.05),(.135,.22),(.12,.22),(.10,.06),(0,.05)]; bowl=[(0,.02),(.12,.02),(.22,.12),(.24,.16),(.21,.15),(.10,.05),(0,.04)]
    cs=[(.62,.25,.14),(.15,.28,.32),(.7,.55,.35),(.32,.35,.2),(.45,.18,.28),(.75,.70,.62)]
    n=9
    for i in range(n):
        for s in(-1,1):
            x=tx0+.95+i*(tx1-tx0-1.9)/(n-1)+R_.normal(0,.10); y=yt+s*(.58+R_.normal(0,.05)); c=mat('c',cs[R_.integers(0,6)],.35,coat=.4)
            if R_.random()<.45: lathe([(r,.24-z) for r,z in cup],(x+.28,y,1.08),c,scale=1.15)
            else: lathe(cup,(x+.28,y,1.08),c,scale=1.15)
            lathe(bowl,(x,y+R_.normal(0,.04),1.08),mat('b',cs[R_.integers(0,6)],.35,coat=.4),scale=1.1)
    for x in(-4.2,.3,4.6): rjar((x,yt,1.09),1.25)
    for i in range(8):
        stool(tx0+1.0+i*1.83+R_.normal(0,.12),8.55+R_.normal(0,.07),m); stool(tx0+1.0+i*1.83+R_.normal(0,.12),12.0+R_.normal(0,.07),m)
    for x in(9.4,16.4): lamp(X(x),10.2,3.7,m,190)
    cam_room(S,out)
def room_tail(S,out):
    m,bg=common(S); global PL; yb,yf,H=shell(m,botdoor=False); fr=mat('frost',(.62,.74,.86),.6,bump=(30,1)); 
    # cistern
    cx=X(6.0); cy=Y(7.6); g=mat('cis',(.13,.22,.26),.28,coat=.7,noise=(2,(.07,.13,.17)),bump=(6,.2)); lathe([(0,0),(1.35,0),(1.6,.35),(1.72,1.4),(1.6,2.5),(1.15,3.1),(.55,3.3),(.5,3.6),(.62,3.7),(.4,3.72),(0,3.6)],(cx,cy,0),g,n=72)
    for z,r in((.45,1.66),(1.5,1.76),(2.45,1.64)): tube([(cx+r*np.cos(a),cy+r*np.sin(a),z) for a in np.linspace(0,2*np.pi,60)],.07,m['brass'])
    r=np.random.default_rng(2); p=[]; a=-1.9; z=2.75
    while z>.25: rr=np.interp(z,[0,.35,1.4,2.5,3.1],[1.35,1.6,1.72,1.6,1.15])+.02; p.append((cx+rr*np.cos(a),cy+rr*np.sin(a),z)); z-=.14; a+=r.normal(.03,.075)
    tube(p,.035,mat('crk',(.8,.92,1),.3,emit=1.2,emitcol=(.6,.85,1))); 
    for q in p[4::3]: 
        for _ in range(7): lathe([(0,.05),(.05,.02),(.04,-.03),(0,-.12)],(q[0]+r.normal(0,.10),q[1]-.05,q[2]+r.normal(0,.09)),fr,n=8)
    pts=[]; 
    for _ in range(420):  # frost bloom at foot
        a=r.uniform(-np.pi,0); q=1.5+abs(r.normal(0,.55)); pts.append((cx+q*np.cos(a),cy+q*np.sin(a)*.9))
    for x,y in pts: lathe([(0,.10),(.07,.05),(.10,0)],(x,y,0),fr,n=7,scale=r.uniform(.4,1.3))
    # pipes
    for x,zt in((X(8.6),4.6),(X(9.1),3.6)): tube([(cx,cy,3.7),(cx,cy,zt+.4),(cx+.3,yb-.5,zt+.7),(x,yb-.5,zt+.7),(x,yb-.5,0)],.10,m['iron'])
    for zt in(5.3,): tube([(X(12.8),yb-.45,zt),(X(22.8),yb-.45,zt)],.11,m['iron']); 
    for x in(14.2,16.4,20.6): tube([(X(x),yb-.45,5.3),(X(x),yb-.45,.1)],.08,m['iron']); lathe([(0,.1),(.16,.1),(.16,-.1),(0,-.1)],(X(x),yb-.45,2.6),m['brass'])
    porthole(X(18.5),3.2,.9,yb,m,bg)
    # workbench w/ tools
    bx=X(19.3); by=Y(9.2,.95); box((bx,by,.95),(4.6,1.2,.14),m['wood2']); 
    for s in(-1,1): box((bx+s*2.0,by,.45),(.2,1.0,.9),m['wood'])
    for i in range(9): x=bx-1.9+i*.46; tube([(x,by+.35,1.05),(x+r.normal(0,.1),by-.3,1.05)],.035,m['iron'] if i%2 else m['wood']); lathe([(0,.05),(.07,.05),(.07,-.05),(0,-.05)],(x,by+.38,1.07),m['brass'],n=12)
    rjar((bx+1.6,by,1.02),1.2)
    # buckets catching drips; suit lock left-bottom; patches
    for tx,ty in((8.6,9.0),(7.4,10.4),(9.7,10.6)): lathe([(0,.05),(.28,.05),(.36,.55),(.39,.55),(.31,0),(0,0)],(X(tx),Y(ty),0),m['iron']); lathe([(0,.40),(.335,.40)],(X(tx),Y(ty),0),mat('w',(.1,.25,.35),.03,coat=1))
    hx=X(12.0); hy=Y(13.6); lathe([(0,.10),(1.0,.10),(1.0,.04),(1.18,.04),(1.18,.18),(1.32,.18),(1.36,0)],(hx,hy,0),m['iron']); 
    for a in np.linspace(0,2*np.pi,9)[:-1]: lathe([(0,.24),(.06,.22),(.07,.16)],(hx+1.25*np.cos(a),hy+1.25*np.sin(a),0),m['brass'],n=10)
    tube([(hx+.45*np.cos(a),hy+.45*np.sin(a),.22) for a in np.linspace(0,2*np.pi,40)],.06,m['brass']); tube([(hx-.45,hy,.22),(hx+.45,hy,.22)],.05,m['brass'])
    box((X(3.2),Y(13.2),.45),(2.0,1.0,.9),m['wood']); box((X(3.2),Y(13.2),.9),(2.06,1.05,.1),m['wood2']); stool(X(16.2),11.6,m); stool(X(20.8),12.2,m)
    hanging(X(21.6),1.7,6.4,2.4,yb,'fern')
    for x in(10.2,15.6): lamp(X(x),9.6,3.6,m,120)
    point((cx+.3,cy-2.6,1.6),70,(.45,.70,1),.3); cam_room(S,out)
if __name__=='__main__': globals()['room_'+sys.argv[1]](int(sys.argv[3]),sys.argv[2])
