# Things for the four small games of 1.22: luggage, a catch of fish, a hat. Run it beside kit.py,
# keep.py and post.py from evenings-aboard-SPOILERS/src:  python3 fun.py b_umbrella f_silver hat ...
import sys; ARGV=sys.argv[:]; sys.argv=['x']
exec(open('keep.py').read().split('for k in which:')[0])
from post import paint
import cv2
OUT='out/'
def top(w,h,px=112,samples=90):
    # luggage, seen from straight above; one cell is one unit, and it's drawn a little smaller than its cells
    s=reset(samples,(int(w*px),int(h*px)),True,4); world((.62,.56,.60),.5); cam((0,0,12),(0,0,0),ortho=max(w,h))
    area((-3.5,3.5,6),(0,0,0),1.8,620,(1,.88,.70)); area((4,-3,4),(0,0,0),2.5,130,(.62,.70,1)); return s
def side(w=1.25,h=1.25,px=150,samples=90):
    s=reset(samples,(int(w*px),int(h*px)),True,4); world((.62,.56,.60),.5); cam((0,-10,1.8),(0,0,0),ortho=max(w,h))
    area((-3,-4,5),(0,0,0),1.6,520,(1,.88,.70)); area((4,-2,1),(0,0,0),2.5,130,(.62,.70,1)); return s
cloth=lambda n,c,b=(60,.35):mat(n,c,.85,sheen=.4,bump=b,noise=(5,tuple(x*.78 for x in c)))
wood=lambda:mat('wo',(.50,.28,.13),.5,noise=(5,(.36,.18,.07)),bump=(30,.15),coat=.3)

def b_umbrella():
    top(4,1); c=cloth('u',(.10,.30,.36)); n=10
    V=[];Fc=[];K=40
    for i in range(K):
        u=i/(K-1); x=-1.55+u*2.35; r=.05+.24*math.sin(min(1,u*1.12)*math.pi*.62)**.8*(1 if u<.93 else 1-(u-.93)*6)
        for j in range(60): a=j*2*math.pi/60; q=r*(1+.16*math.cos(a*7+u*5)); V.append((x,q*math.cos(a),q*math.sin(a)+.1))
    Fc=[(i*60+j,i*60+(j+1)%60,(i+1)*60+(j+1)%60,(i+1)*60+j) for i in range(K-1) for j in range(60)]
    mesh('um',V,Fc,c); tor(M['brass'](),(-.05,0,.1),.235,.03,(0,math.pi/2,0)); w=wood()
    tube(M['brass'](),[(-1.86,0,.1),(-1.7,0,.1),(-1.5,0,.1)],.03); tube(w,[(.7,0,.12),(1.2,0,.14),(1.55,.0,.15),(1.84,.08,.15),(1.84,.34,.15),(1.62,.36,.15),(1.54,.26,.15)],.06)
def b_boot():
    # one tall boot lying on its side: toe top left, heel top right, leg down
    top(2,2); l=mat('le',(.42,.20,.10),.42,noise=(4,(.30,.12,.06)),bump=(40,.25),coat=.35); so=mat('so',(.06,.05,.05),.8)
    f=F((-1,-1,-.35),(1,1,.45),150); f.d=f.cap((.52,-.80,0),(.52,.40,0),.33,.30); f.add(f.cap((.48,.50,0),(-.55,.52,0),.31,.26),.14); f.cut(f.ell((.52,-1.0,.0),(.26,.22,.30)),.03); f.mesh('b',l)
    tube(so,[(.86,.70,-.02),(.60,.90,-.02),(0,.86,-.02),(-.5,.82,-.02),(-.86,.66,-.02)],.075); tor(M['brass'](),(.52,-.42,.33),.07,.018); box(mat('st',(.22,.10,.05),.5),(.52,-.42,.30),(.70,.11,.06),.02)
    for i in range(4): tube(mat('la',(.80,.62,.34),.7),[(.30+i*.0,.28-i*.13,.30),(.52,.24-i*.13,.36),(.74,.28-i*.13,.30)],.022)
def b_kettle():
    top(2,2); e=mat('en',(.13,.42,.40),.18,coat=1,noise=(3,(.10,.34,.34))); lathe(e,[(0,-.2),(.62,-.2),(.72,.0),(.70,.22),(.50,.42),(.34,.48),(0,.48)],(-.10,-.06,0),96); cr=mat('cr',(.93,.86,.70),.25,coat=1)
    lathe(cr,[(.34,.47),(.33,.52),(.18,.57),(0,.58)],(-.10,-.06,0),64); ball(wood(),(-.10,-.06,.64),.085); tube(e,[(.42,.36,.10),(.66,.58,.20),(.86,.80,.34)],.12,taper=[1.2,.9,.6]); tor(M['brass'](),(-.10,-.06,.40),.46,.018)
    tube(wood(),[(-.62,.30,.5),(-.52,.42,.86),(-.10,.0,1.0),(.30,-.44,.86),(.40,-.56,.5)],.05)
    box(mat('lb',(.96,.94,.86),.7),(-.10,-.55,.36),(.50,.20,.02),.01,(.55,0,0))
    for i in range(3): box(mat('in',(.16,.14,.20),.8),(-.10,-.50-i*.055,.40-i*.03),(.36-.1*(i==2),.018,.015),.002,(.55,0,0))
def b_wrench():
    # a T-handled valve key, handle along the top
    top(3,2); s=M['steel'](); r=mat('rd',(.66,.13,.09),.35,coat=.6)
    tube(r,[(-1.32,.5,.1),(-.6,.5,.1),(.6,.5,.1),(1.32,.5,.1)],.15); [ball(M['brass'](),(x,.5,.1),.20) for x in(-1.30,1.30)]; cyl(s,(0,.5,.1),.27,.36,(0,0,0),.05)
    tube(s,[(0,.4,.1),(0,0,.1),(0,-.5,.1)],.12); prim('cylinder',s,(0,-.66,.1),(math.pi/2,0,0),(1,1,1),.03,radius=.28,depth=.48,vertices=6); prim('cylinder',M['dark'](),(0,-.905,.1),(math.pi/2,0,0),(1,1,1),0,radius=.19,depth=.02,vertices=6)
def b_marigolds():
    top(2,2); lathe(M['clay'](),[(0,-.3),(.60,-.3),(.80,.25),(.86,.25),(.86,.40),(.74,.40),(.72,.2),(0,.2)],n=96); cyl(mat('ea',(.12,.07,.04),.95,bump=(20,.8)),(0,0,.24),.72,.05); g=np.random.default_rng(4); lf=mat('lf',(.10,.30,.08),.6,sss=.2)
    for i in range(70): a=g.uniform(0,6.283); q=.86*math.sqrt(g.random()); prim('uv_sphere',lf,(q*math.cos(a),q*math.sin(a),.34+g.uniform(0,.12)),(g.uniform(-.5,.5),g.uniform(-.5,.5),a),(.17,.06,.02),radius=1,segments=12,ring_count=6)
    P=[(0,0,.27),(.50,.12,.24),(-.42,.36,.25),(-.46,-.30,.24),(.12,-.54,.22),(.16,.54,.22),(.50,-.38,.17)]
    for j,(x,y,R) in enumerate(P):
        m=mat('p%d'%j,((1,.42,.03),(1,.60,.05),(.95,.28,.03))[j%3],.55,sss=.35)
        for ring in range(5):
            n=16-ring*2; rr=R*(1-ring*.2)
            for k in range(n): a=k*2*math.pi/n+ring*.3; prim('uv_sphere',m,(x+rr*.62*math.cos(a),y+rr*.62*math.sin(a),.50+ring*.035),(0,-.35-ring*.12,a),(rr*.42,rr*.26,.02),radius=1,segments=10,ring_count=6)
def b_scarf():
    # Pim knitted it. cells: down the left, across, and down the right
    top(2,3); K=360; pts=np.array([(-.5,1.36),(-.5,.9),(-.5,.35),(-.46,-.02),(-.2,-.02),(.2,.02),(.46,.02),(.5,-.35),(.5,-.9),(.5,-1.3)]); from scipy.interpolate import splprep,splev
    t,_=splprep(pts.T,s=.01,k=3); u=np.linspace(0,1,K); X=np.array(splev(u,t)).T; D=np.array(splev(u,t,der=1)).T; D/=np.linalg.norm(D,axis=1,keepdims=True); N=np.c_[-D[:,1],D[:,0]]; W=26; V=[];C=[]; cols=[(.72,.13,.14),(.95,.75,.28),(.12,.40,.44),(.94,.88,.76)]
    for i in range(K):
        for j in range(W): q=(j/(W-1)-.5)*.74; z=.12+.045*math.cos(q*9)+.02*abs(math.sin(u[i]*170))*(1 if j%2 else .6)+.03*math.sin(u[i]*13+q*4); V.append((X[i,0]+N[i,0]*q,X[i,1]+N[i,1]*q,z)); C.append(cols[int(u[i]*13)%4])
    mesh('sc',V,[(i*W+j,i*W+j+1,(i+1)*W+j+1,(i+1)*W+j) for i in range(K-1) for j in range(W-1)],mat('sm',(.5,.2,.1),.9,attr='Col',sheen=.5,bump=(70,.5)),True,np.array(C))
    for e,sg in((0,1),(K-1,-1)):
        for j in range(9): q=(j/8-.5)*.66; x,y=X[e]+N[e]*q; tube(mat('f%d%d'%(e,j),cols[j%4],.9),[(x,y,.12),(x+.02,y+sg*.05,.12),(x-.01,y+sg*.11,.10)],.026)
def b_book():
    top(2,1); c=mat('bk',(.30,.09,.22),.55,noise=(4,(.22,.06,.16)),bump=(50,.25)); box(c,(0,0,.02),(1.80,.84,.05),.03); box(mat('pg',(.93,.88,.74),.8,bump=(90,.3)),(.02,-.01,.14),(1.72,.76,.20),.02); box(c,(0,0,.27),(1.80,.84,.05),.03); g=mat('go',(.88,.66,.28),.3,metal=1)
    for y in(-.33,.33): box(g,(0,y,.30),(1.60,.025,.012),.004)
    for x in(-.79,.79): box(g,(x,0,.30),(.025,.66,.012),.004)
    tor(g,(0,0,.30),.19,.02); tor(g,(.02,-.01,.30),.10,.016); ball(g,(0,0,.30),.035)
    tube(mat('rb',(.80,.20,.18),.6),[(.5,-.36,.16),(.52,-.44,.14),(.60,-.47,.12)],.03)
def b_mango():
    top(1,1); f=F((-.5,-.5,-.35),(.5,.5,.4),110); f.d=f.ell((-.03,-.05,0),(.35,.27,.26)); f.add(f.ell((.14,.10,0),(.22,.21,.21)),.12); V=f.mesh('m',mat('mg',(.92,.45,.05),.3,coat=.6,sss=.2,noise=(1.6,(.72,.10,.06)))); tube(wood(),[(.28,.22,.08),(.35,.30,.12),(.38,.36,.16)],.025); prim('uv_sphere',mat('l',(.12,.34,.10),.5),(.24,.36,.14),(0,.2,2.5),(.15,.06,.012),radius=1)
def b_letter():
    top(1,1); p=mat('pp',(.93,.88,.76),.8,bump=(60,.15)); box(p,(0,0,.03),(.84,.62,.05),.01,(0,0,.06)); d=mat('ln',(.66,.58,.46),.8)
    for a,b in(((-.40,.26),(0,-.04)),((.40,.30),(0,-.04))): tube(d,[(a[0],a[1],.062),((a[0]+b[0])/2,(a[1]+b[1])/2,.066),(b[0],b[1],.064)],.010)
    cyl(mat('wx',(.62,.07,.09),.3,coat=.8),(0,-.04,.07),.105,.04,bev=.015); tor(mat('w2',(.52,.05,.07),.3,coat=.8),(0,-.04,.09),.06,.012)

def fish(body,belly,stripe,L=.52,H=.21,seed=1,fin=None):
    side(); fin=fin or stripe; f=F((-.62,-.2,-.4),(.62,.2,.4),130); f.d=f.ell((.03,0,0),(L*.86,.11,H)); f.add(f.ell((-.36,0,0),(.20,.05,H*.35)),.10); v,fc,_,_=measure.marching_cubes(f.d,0); v=v*f.h+f.lo; x,z=v[:,0],v[:,2]
    t=np.clip((z+.02)/H*.8+.45,0,1)[:,None]; C=np.array(belly)*(1-t)+np.array(body)*t; s=(np.sin(x*22+z*7)>.45)&(z>-.06)&(x<.24); C[s]=C[s]*.35+np.array(stripe)*.65
    mesh('f',v,fc[:,::-1],mat('fm',(.5,.5,.5),.22,attr='Col',coat=.9,bump=(46,.18)),True,C); m=mat('fi',fin,.4,sss=.3,coat=.3)
    def finm(P): n=len(P); mesh('fn',[(a,-.012,b) for a,b in P]+[(a,.012,b) for a,b in P],[tuple(range(n)),tuple(range(2*n-1,n-1,-1))]+[(i,n+i,n+(i+1)%n,(i+1)%n) for i in range(n)],m,False)
    finm([(-.46,.03),(-.62,.24),(-.55,.04),(-.60,-.22),(-.46,-.03)]); finm([(-.16,H*.82),(-.10,H+.13),(.12,H+.09),(.22,H*.78)]); finm([(-.08,-H*.80),(-.12,-H-.09),(.06,-H*.88)])
    prim('uv_sphere',m,(.10,-.115,-.03),(0,.5,.15),(.09,.012,.045),radius=1); ball(mat('ew',(.96,.94,.86),.2,coat=1),(.345,-.066,.045),.050); ball(mat('eb',(.02,.02,.03),.1,coat=1),(.362,-.106,.048),.026); tube(mat('mo',(.25,.12,.12),.6),[(.455,-.035,-.035),(.43,-.06,-.05),(.40,-.075,-.045)],.009)
def f_silver(): fish((.16,.36,.46),(.86,.88,.84),(.08,.22,.34))
def f_gold(): fish((.92,.46,.08),(.98,.86,.58),(.72,.16,.06),.46,.26,2)
def f_long(): fish((.12,.42,.26),(.80,.86,.56),(.90,.80,.30),.58,.13,3,(.80,.36,.20))
def f_antique(): fish((.36,.30,.27),(.62,.56,.46),(.24,.20,.19),.52,.20,4)
def f_crab():
    side(); m=mat('cb',(.80,.16,.10),.35,coat=.7,bump=(30,.3),noise=(6,(.90,.36,.14))); prim('uv_sphere',m,(0,0,-.05),(0,0,0),(.30,.20,.18),radius=1,segments=48,ring_count=24)
    for s in(-1,1):
        for k in range(3): tube(m,[(s*.24,-.04,-.10-k*.03),(s*(.40+.05*k),-.08,.02-k*.09),(s*(.48+.02*k),-.08,-.22-k*.05)],.026,taper=[1,1,.5])
        tube(m,[(s*.22,-.08,.02),(s*.40,-.16,.10),(s*.40,-.18,.26)],.045); g=F((s*.40-.2,-.36,.18),(s*.40+.2,.02,.60),70); g.d=g.ell((s*.40,-.18,.38),(.12,.07,.16)); g.cut(g.cap((s*.40-s*.03,-.18,.42),(s*.40-s*.05,-.18,.60),.02,.06),.02); g.mesh('c',m)
        tube(m,[(s*.08,-.14,.10),(s*.09,-.16,.20)],.018); ball(mat('w',(.97,.95,.88),.2,coat=1),(s*.09,-.16,.23),.05); ball(mat('k',(.02,.02,.02),.1),(s*.075,-.205,.232),.024); tube(mat('br',(.35,.05,.04),.6),[(s*.03,-.20,.275),(s*.09,-.21,.295),(s*.14,-.20,.33)],.014)
def f_lunch():
    side(); c=mat('lc',(.86,.80,.62),.85,bump=(40,.4)); f=F((-.45,-.35,-.4),(.45,.35,.5),100); f.d=f.ell((0,0,-.10),(.34,.26,.22)); f.add(f.cap((0,0,.08),(0,0,.16),.07,.05),.10); f.add(f.ell((-.15,0,.27),(.14,.06,.09)),.05); f.add(f.ell((.15,0,.27),(.14,.06,.09)),.05); f.mesh('l',c); st=mat('ss',(.16,.42,.40),.7); tor(st,(0,0,.145),.085,.022)
    for x in(-.2,0,.2): tube(st,[(x*.5,-.12,.06),(x*1.1,-.27,-.10),(x*.9,-.17,-.27)],.012)
def f_boot():
    side(); l=mat('le',(.22,.28,.20),.35,noise=(4,(.14,.20,.16)),bump=(40,.25),coat=.5); f=F((-.5,-.22,-.5),(.5,.22,.55),110); f.d=f.cap((-.14,0,.40),(-.14,0,-.20),.17,.15); f.add(f.cap((-.12,0,-.26),(.28,0,-.29),.145,.13),.08); f.cut(f.ell((-.14,0,.55),(.14,.14,.16)),.02); f.mesh('b',l); so=mat('so',(.07,.06,.06),.8); tube(so,[(-.28,0,-.41),(0,0,-.41),(.2,0,-.42),(.42,0,-.40)],.05); w=mat('wd',(.12,.36,.16),.5,sss=.2); tube(w,[(-.28,-.12,.52),(-.32,-.18,.30),(-.22,-.20,.05),(-.30,-.2,-.12)],.022)
def f_basket():
    s=reset(100,(480,330),True,4); world((.62,.56,.60),.5); cam((0,-10,3.6),(0,0,0),ortho=1.6); area((-3,-4,5),(0,0,0),1.6,520,(1,.88,.70)); area((4,-2,1),(0,0,0),2.5,130,(.62,.70,1))
    a=mat('w1',(.72,.50,.24),.7,noise=(8,(.56,.36,.15))); b=mat('w2',(.16,.42,.38),.7); n=26; H=11
    for j in range(H):
        z=-.36+j*.062; r=.50+.018*j; P=[((r+.018*(1 if (i+j)%2 else -1))*math.cos(i*2*math.pi/(2*n))*1.18,(r+.018*(1 if (i+j)%2 else -1))*.72*math.sin(i*2*math.pi/(2*n)),z) for i in range(2*n)]; tube(b if j in(6,7) else a,P,.034,True)
    P=[(.70*1.02*math.cos(i*.2513),.70*.72*math.sin(i*.2513),.33) for i in range(25)]; tube(a,P,.05,True); prim('cylinder',mat('dk',(.13,.07,.03),.9),(0,0,-.30),(0,0,0),(1.15,.7,1),0,radius=.52,depth=.03,vertices=48)
    for x in(-1,1): tube(a,[(x*.62,-.18,.30),(x*.80,-.12,.44),(x*.80,.12,.44),(x*.62,.18,.30)],.032)
def hat(col=((.92,.74,.62),(.72,.20,.22),(.97,.90,.80))):
    s=reset(110,(520,440),True,4); world((.60,.50,.66),.5); cam((0,-10,3.2),(0,0,.0),ortho=2.6); area((-3.5,-4,5.5),(0,0,0),1.8,680,(1,.84,.66)); area((4,-2,1.5),(0,0,0),2.5,190,(.56,.52,1))
    A,Z=220,120; V=[];C=[]
    for i in range(Z):
        u=i/(Z-1); r=1.12*math.sin(u*math.pi*.5)**.72+.05*max(0,u-.86)*7*.5; z=1.12*math.cos(u*math.pi*.5)**.8-.52
        for j in range(A):
            a=j*2*math.pi/A; w=math.sin(a*1+math.log(u+.05)*5.2); rib=.022*math.sin(a*26)*u; fl=.05*math.sin(a*7)*max(0,u-.75)*4; rr=r+rib+.035*w*(1-u*.5); V.append((rr*math.cos(a)+.10*(1-u),rr*math.sin(a)*.92,z+fl+.04*w*(1-u))); k=np.clip(.5+.5*w+.25*math.sin(a*26)*u,0,1); q=np.array(col[0])*(1-k)+np.array(col[1])*k; C.append(q*(1-max(0,u-.9)*6)+np.array(col[2])*max(0,u-.9)*6)
    mesh('h',V,[(i*A+j,i*A+(j+1)%A,(i+1)*A+(j+1)%A,(i+1)*A+j) for i in range(Z-1) for j in range(A)],mat('hm',(.5,.3,.3),.28,attr='Col',coat=.8,sss=.1,bump=(24,.12)),True,np.clip(np.array(C),0,1))
def hat_rose(): hat()
def crop(k):
    a=cv2.imread(OUT+k+'.png',-1); al=a[...,3]; rgb=paint(a[...,:3],1,1.14,1.10,.96,keep=.55); cv2.imwrite(OUT+k+'.png',np.dstack([rgb,al]))
M.setdefault('dark',lambda:mat('dk',(.03,.03,.04),.7)); M.setdefault('clay',lambda:mat('cl',(.62,.28,.15),.8,bump=(30,.3)))
for k in ARGV[1:]: globals()[k](); render(os.path.abspath(OUT+k+'.png')); crop(k); print('OK',k,flush=True)
