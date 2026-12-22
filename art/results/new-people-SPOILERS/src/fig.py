import sys; sys.path.insert(0,'/tmp/work/art3d')
from body import *
from PIL import Image
def legs(step,cloth,boot):
    f=F((-.6,-1.1,-3.15),(.6,1.1,-1.9),80); g=F((-.65,-1.25,-3.2),(.65,1.1,-2.5),80)
    for s in(-1,1):
        y=(s*.50 if step else 0); lift=.10 if step and s<0 else 0
        k=(s*.19,y*.55-.06,-2.45); a=(s*.20,y,-2.90+lift)
        f.add(f.cap((s*.18,.05,-1.95),k,.20,.17),.05); f.add(f.cap(k,a,.17,.13),.05)
        g.add(g.cap((s*.20,y,-2.62+lift),(s*.20,y,-2.98+lift),.165,.15),.03); g.add(g.ell((s*.205,y-.14,-3.02+lift),(.165,.30,.12)),.06)
    f.mesh('legs',mat('trs',cloth,.9)); g.mesh('boots',mat('boot',boot,.6,bump=(20,.4)))
def paws(pal,step):
    m=mat('paw',np.array(pal['pale'])*.8,.8); sl=mat('sleeve',(.32,.26,.22),.9)
    for s,(hx,hy,hz) in ((1,(.42,-.66,-1.50)),(-1,(-.44,-.50+(-.12 if step else 0),-1.62))):
        f=F((-.95,-1,-2.0),(.95,.6,-.8),60); f.add(f.cap((s*.45,.02,-1.12),(s*.62,-.18,-1.5),.15,.15),.03); f.add(f.cap((s*.62,-.18,-1.5),(hx,hy+.10,hz),.15,.13),.05); f.mesh('arm',sl)
        g=F((-.95,-1,-2.0),(.95,.6,-.8),60); g.add(g.ell((hx,hy,hz),(.10,.12,.10)),.03); g.mesh('paw',m)
def sheet(who,out,H,px=288,S=16,stoop=0):
    cells={}
    for step in (0,1):
        reset(S,(px,px),True,threads=2); world((.35,.36,.45),.75); pal,hm=dress(who,jarpos=(.05,-.62,-1.72))
        legs(step,(.12,.11,.14),(.17,.09,.05)); paws(pal,step)
        E_=bpy.data.objects.new('root',None); bpy.context.collection.objects.link(E_)
        for o in list(bpy.context.collection.objects):
            n=o.name.split('.')[0]
            if n in('legs','boots','arm','paw'): o.location.z+=.27
            if o is not E_: o.parent=E_
        if stoop:
            for o in bpy.context.collection.objects:
                if o.name.split('.')[0] in ('head','eye','fur','lash','lid','nose','ant','barb','brow'): o.location.y-=.22; o.location.z-=.16
        top=1.40 if who!='gold' else 1.12; bot=-2.90; c=(top+bot)/2; h=top-bot
        cam((0,-12,c+3.1),(0,0,c),50,ortho=h*96/H)
        area((-4,-6,6),(0,0,-1),2.5,1250,(1,.90,.76)); area((5,3,3),(0,0,-1),2,500,(.62,.60,1)); area((3,-6,0),(0,0,-1),4,250,(.8,.85,1))
        for i,a in enumerate((0,-90,90,180)):
            E_.rotation_euler=(0,0,math.radians(a)); p=f'/tmp/work/c_{who}_{step}_{i}.png'; render(p); cells[step,i]=Image.open(p).convert('RGBA')
    W=Image.new('RGBA',(384,192))
    for (r,c_),im in cells.items():
        A=np.array(im); im=im.resize((96,96),Image.LANCZOS); a=np.array(im); a[a[...,3]<14]=0; im=Image.fromarray(a)
        b=im.getbbox(); f=Image.new('RGBA',(96,96)); f.paste(im,(0,(92-b[3]) if r==0 else (92-b[3]))); W.paste(f,(c_*96,r*96))
    W.save(out); print(out,W.getbbox())
if __name__=='__main__': sheet(sys.argv[1],sys.argv[2],int(sys.argv[3]),stoop=len(sys.argv)>4)
