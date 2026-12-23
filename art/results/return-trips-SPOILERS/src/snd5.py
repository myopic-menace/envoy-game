# The radio on Brink (fuzz, and three things in it), and the sound of a dart.
import numpy as np, subprocess
from scipy.signal import butter, sosfilt
R=44100; A='/home/user/envoy-game/game-SPOILERS/audio/'
r=np.random.default_rng(12)
def t(d): return np.arange(int(d*R))/R
def bp(y,a,b,o=2): return sosfilt(butter(o,[a,b],btype='band',fs=R,output='sos'),y)
def wav(p,y):
    y=np.asarray(y); y=y/np.abs(y).max()*.8
    subprocess.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(R),'-ac','1','-i','-',p],input=y.astype('f4').tobytes(),check=True)
def loop(y,x=1.0):           # the end is folded over the beginning, so that it goes round
    k=int(x*R); w=np.linspace(0,1,k); y=y.copy(); y[:k]=y[:k]*np.sqrt(w)+y[-k:]*np.sqrt(1-w); return y[:-k]
def ogg(n,y,lufs=-20):
    y=np.asarray(y); y=y/np.abs(y).max()*.8
    subprocess.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(R),'-ac','1','-i','-','-af','loudnorm=I=%d:TP=-2'%lufs,'-ar','44100','-c:a','libvorbis','-q:a','3',A+n+'.ogg'],input=y.astype('f4').tobytes(),check=True)
# fuzz: a hiss that breathes, with crackle in it, and a thin whistle wandering behind
x=t(9); n=r.normal(0,1,len(x)); y=bp(n,500,5200)*(1+.35*np.sin(2*np.pi*x/8*2)+.2*np.sin(2*np.pi*x/8*5))
c=np.zeros(len(x)); c[r.integers(0,len(x),260)]=r.normal(0,1,260)*9; y+=bp(c,900,6500)*1.2
f=1500+500*np.sin(2*np.pi*x/8); y+=.10*np.sin(2*np.pi*np.cumsum(f)/R)*(.5+.5*np.sin(2*np.pi*x/8*3)); ogg('rad_fuzz',loop(y),-22)
# a duck, on some water
x=t(11); y=bp(r.normal(0,1,len(x)),250,1400)*.05*(1+.5*np.sin(2*np.pi*x*.7))
def quack(d,f0,a):
    q=t(d); f=f0*(1.12-.35*q/d); p=np.cumsum(f)/R; s=2*((p)%1)-1; s=bp(s,700,1700)*1.0+bp(s,2300,3300)*.6
    return a*s*np.minimum(1,q/.015)*np.minimum(1,(d-q)/.05)*(1+.3*np.sin(2*np.pi*38*q))
for at,run in ((.8,5),(4.4,2),(6.2,7),(9.0,1)):
    for k in range(run):
        q=quack(.21-.012*k,235-7*k,.9*.87**k); i=int((at+.27*k)*R); y[i:i+len(q)]+=q
for at in r.uniform(.2,10.5,16):    # drips and dabbling
    q=t(.09); s=.16*np.sin(2*np.pi*(700*q+4200*q*q))*np.exp(-q*40); i=int(at*R); y[i:i+len(s)]+=s
ogg('rad_duck',loop(y))
# somebody doing the washing-up, and humming; she doesn't know that she's on
N=17; x=t(N); y=np.zeros(len(x)); b=.62
tune=[(67,2),(64,1),(65,2),(62,1),(64,1),(65,1),(67,1),(72,3),(71,2),(69,1),(67,2),(64,1),(62,1),(64,1),(62,1),(60,3)]
at=.6
for m,l in tune:
    d=l*b; q=t(d); f=220*2**((m-12-57)/12)*(1+.012*np.sin(2*np.pi*5.1*q)*np.minimum(1,q/.35)-.03*np.exp(-q*14)); p=2*np.pi*np.cumsum(f)/R
    s=np.sin(p)+.55*np.sin(2*p)+.22*np.sin(3*p)+.10*np.sin(4*p); s+=bp(r.normal(0,1,len(q)),900,3000)*.03
    s*=np.minimum(1,q/.07)*np.minimum(1,(d-q)/.10)*(.75+.25*np.sin(np.pi*q/d)); i=int(at*R); y[i:i+len(s)]+=.55*s; at+=d
w=bp(r.normal(0,1,len(x)),900,4200); w*=np.clip(np.sin(2*np.pi*x*.37)+.4*np.sin(2*np.pi*x*1.1),0,1.4)*.05; y+=w
for at in r.uniform(.3,16,15):      # plates
    q=t(.35); f=r.choice([1850,2300,2750,3300]); s=.13*(np.sin(2*np.pi*f*q)+.6*np.sin(2*np.pi*f*1.63*q)+.4*np.sin(2*np.pi*f*2.4*q))*np.exp(-q*22); i=int(at*R); s=s[:len(y)-i]; y[i:i+len(s)]+=s
ogg('rad_song',loop(y,.5))
# trees: the wind arriving and going by in the leaves, and one bird, a long way up
N=25; x=t(N); g=sum(a*np.sin(2*np.pi*x*k/24+p) for k,a,p in((2,.5,0),(3,.4,1.7),(5,.3,.4),(9,.16,2.2))); g=np.clip(.55+.5*g,.12,1.6)
leaf=bp(r.normal(0,1,len(x)),1800,7800)*g**1.6; low=bp(r.normal(0,1,len(x)),160,700)*g; pat=np.zeros(len(x)); k=r.integers(0,len(x),2600); pat[k]=r.normal(0,1,2600)*6*g[k]; pat=bp(pat,2500,8000)
y=.55*leaf+.45*low+.8*pat
def chirp(f0,f1,d,a): q=t(d); f=f0+(f1-f0)*(q/d)+120*np.sin(2*np.pi*26*q); return a*np.sin(2*np.pi*np.cumsum(f)/R)*np.sin(np.pi*q/d)**.7
for at,ph in ((2.2,[(3100,3700,.13),(3700,2900,.17),(3300,3300,.24)]),(7.6,[(3100,3700,.13),(3700,2900,.17),(3300,3300,.24),(4000,2700,.20)]),(13.4,[(3500,3900,.10)]*4),(18.9,[(3100,3700,.13),(3700,2900,.17),(3300,3300,.30)])):
    for f0,f1,d in ph:
        s=chirp(f0,f1,d,.75); i=int(at*R); y[i:i+len(s)]+=s; e=int((at+.19)*R); y[e:e+len(s)]+=.22*s; at+=d+.06
ogg('rad_trees',loop(y))
q=t(.22); s=np.sin(2*np.pi*(150*q+10*(1-np.exp(-q*50))/50*20))*np.exp(-q*30)+bp(r.normal(0,1,len(q)),900,4200)*np.exp(-q*85)*1.1+.18*np.sin(2*np.pi*410*q)*np.exp(-q*22); wav(A+'dart.wav',s*np.minimum(1,(.22-q)/.03))
q=t(.55); s=np.zeros(len(q))
for at,f in((0,1900),(.09,2500),(.16,1700),(.21,2900),(.25,2100)):
    i=int(at*R); z=q[:len(q)-i]; s[i:]+=(np.sin(2*np.pi*f*z)+.5*np.sin(2*np.pi*f*1.7*z))*np.exp(-z*48)*(1-at*2)
wav(A+'clatter.wav',s*np.minimum(1,(.55-q)/.05))
