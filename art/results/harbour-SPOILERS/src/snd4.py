import numpy as np, wave, subprocess, sys
from scipy.signal import butter,sosfilt,fftconvolve
R=44100; A=(sys.argv[1] if len(sys.argv)>1 else ".")+"/"
def save(p,x,ch=1):
    x=x/np.abs(x).max()*.8 if ch==1 else x*.9; d=(np.clip(x,-1,1)*32767).astype('<i2'); w=wave.open(p,'w'); w.setnchannels(ch); w.setsampwidth(2); w.setframerate(R); w.writeframes(d.tobytes()); w.close()
def t(d): return np.arange(int(d*R))/R
r=np.random.default_rng(45); hz=lambda m:440*2**((m-69)/12)
def bp(x,a,b,o=2): return sosfilt(butter(o,[a,b],btype='band',fs=R,output='sos'),x)
def lp(x,a,o=2): return sosfilt(butter(o,a,fs=R,output='sos'),x)
def nz(d): return r.normal(0,1,len(t(d)))
def mode(fs,qs,gs,d): x=t(d); return sum(g*np.sin(2*np.pi*f*x+i)*np.exp(-x*q) for i,(f,q,g) in enumerate(zip(fs,qs,gs)))*np.minimum(1,x/.001)
def put(y,at,g=1.):
    i=int(at*R); j=min(len(buf),i+len(y)); buf[i:j]+=y[:j-i]*g
def out(n,peak=.8):
    y=buf; y[-400:]*=np.linspace(1,0,400); y=y/np.abs(y).max()*peak; save(A+'cue_%s.wav'%n,y)
new=lambda d: np.zeros(int(d*R))
# a cup on a saucer
buf=new(.9); put(mode([2150,3480,5230,7100],[16,20,28,40],[1,.7,.4,.2],.8),0); put(mode([2150,3480,5230],[18,24,30],[1,.6,.3],.7),.085,.45); put(mode([2240,3600],[22,30],[1,.5],.5),.15,.2); out('cup',.6)
# a door knocker, twice and a bit
buf=new(1.1)
for a,g in((0,1),(.24,.9),(.56,1.1)): put(mode([118,205,330,610],[22,26,34,50],[1,.8,.5,.3],.4)+.3*bp(nz(.4),900,2600)*np.exp(-t(.4)*90)+.12*mode([1480,2210],[30,40],[1,.6],.4),a,g)
out('knock')
# coconuts
buf=new(1.15)
for k,a in enumerate((0,.12,.33,.45,.66,.78,.99)): f=(620,470)[k%2]; put(mode([f,f*1.9,f*2.7],[38,55,70],[1,.4,.2],.15)+.25*bp(nz(.15),500,1800)*np.exp(-t(.15)*70),a,1-.09*k)
out('horse')
# dried peas on a tray
buf=new(1.6)
for _ in range(260): a=r.beta(1.4,1.8)*1.45; f=r.uniform(1800,5200); put(mode([f,f*1.6],[90,120],[1,.5],.06),a,r.uniform(.1,.5))
put(bp(nz(1.6),1500,7000)*np.sin(np.pi*t(1.6)/1.6),0,.10); out('rain',.6)
# a brass horn with a rubber bulb, which is a goose
buf=new(.75)
for a,d,f in((0,.24,330),(.30,.40,300)):
    x=t(d); g=f*(1+.10*np.exp(-x*30)-.14*(x/d)**2); ph=2*np.pi*np.cumsum(g)/R; s=sum(np.sin(k*ph)/k**.55 for k in range(1,16)); put(bp(s,480,2600,1)*np.minimum(1,x/.012)*np.minimum(1,(d-x)/.05),a)
out('goose')
# a telephone bell
buf=new(1.3); x=t(1.2); s=np.zeros(len(x))
for a0 in(0,.62):
    for k in range(11): a=a0+k*.042; put(mode([(1180,1420)[k%2],(2960,3560)[k%2],5200],[11,16,30],[1,.45,.15],.55),a,.5)
out('phone',.6)
# a kettle coming to the boil
d=1.35; x=t(d); buf=new(d); f=1100+1150*np.minimum(1,x/.7)**.6+18*np.sin(2*np.pi*7*x); ph=2*np.pi*np.cumsum(f)/R; e=np.minimum(1,x/.35)*np.minimum(1,(d-x)/.18); put((np.sin(ph)+.3*np.sin(2*ph)+.10*nz(d))*e,0); put(bp(nz(d),2500,8000)*e,0,.18); out('kettle',.5)
# a ship's horn: somebody blowing across a bottle
d=1.5; x=t(d); buf=new(d); e=np.minimum(1,x/.12)*np.minimum(1,(d-x)/.35); put((np.sin(2*np.pi*98*x)+.5*np.sin(2*np.pi*147*x)+.25*np.sin(2*np.pi*196*x)+.22*bp(nz(d),80,900))*e,0); out('horn')
# gravel
buf=new(1.15)
for k in range(3):
    for _ in range(70): a=k*.36+r.beta(1.3,3)*.24; put(bp(nz(.03),r.uniform(700,1800),r.uniform(2600,6500))*np.exp(-t(.03)*140),a,r.uniform(.2,1))
    put(mode([95],[30],[1],.2),k*.36,.7)
out('steps',.7)
# how they talk: every word of it learned off the wireless
x=t(.12); ph=2*np.pi*np.cumsum(215+30*np.sin(np.pi*x/.12))/R; s=sum(np.sin(k*ph)/k*(1.6 if k in(3,4,8) else .7) for k in range(1,14)); save(A+'voice_d.wav', # turned down by hand afterwards to .45, to sit with the others
    bp(s,320,2700)/3*np.minimum(1,x/.006)*np.minimum(1,(.12-x)/.03))
# the signature tune, as it came out of the Set, and then as it must have been in the room
beat=60/104.; bars=48; N=int(bars*3*beat*R); wire=np.zeros((N+R*5,2)); full=np.zeros((N+R*5,2))
def add(o,y,at,g,pan=0):
    i=int(max(0,at)*R); j=min(len(o),i+len(y)); y=y[:j-i]; o[i:j,0]+=y*g*np.sqrt((1-pan)/2); o[i:j,1]+=y*g*np.sqrt((1+pan)/2)
def cel(m,d=1.8): x=t(d); f=hz(m); return (np.sin(2*np.pi*f*x)+.35*np.sin(2*np.pi*3*f*x)*np.exp(-x*6)+.18*np.sin(2*np.pi*4.01*f*x)*np.exp(-x*9))*np.exp(-x*2.6)*np.minimum(1,x/.003)*np.minimum(1,(d-x)/.05)
def vln(m,d,v=.0055):
    x=t(d); y=0
    for q in(-.0022,.0,.0025): ph=2*np.pi*np.cumsum(hz(m)*(1+q)*(1+v*np.sin(2*np.pi*(5.2+q*90)*x+m)*np.minimum(1,x/.3)))/R; y=y+sum(np.sin(k*ph)/k**1.25 for k in range(1,9))
    return lp(y,3000,1)*np.minimum(1,x/.09)*np.minimum(1,(d-x)/.14)/3
def clar(m,d): x=t(d); ph=2*np.pi*np.cumsum(hz(m)*(1+.003*np.sin(2*np.pi*4.6*x)*np.minimum(1,x/.4)))/R; return (np.sin(ph)+.42*np.sin(3*ph)+.2*np.sin(5*ph)+.05*np.sin(2*ph))*np.minimum(1,x/.04)*np.minimum(1,(d-x)/.08)
def bs(m,d=.9): x=t(d); f=hz(m); return (np.sin(2*np.pi*f*x)+.4*np.sin(2*np.pi*2*f*x))*np.exp(-x*3.2)*np.minimum(1,x/.008)
F_=[(41,[57,60,65]),(41,[57,60,65]),(38,[57,62,65]),(38,[57,60,65]),(43,[58,62,65]),(36,[58,60,64]),(41,[57,60,65]),(36,[55,58,64]),
    (41,[57,60,65]),(45,[57,60,64]),(46,[58,62,65]),(46,[56,61,65]),(41,[57,60,65]),(38,[57,60,66]),(43,[58,62,65]),(36,[58,60,64])]
T=[[(0,72,2),(2,69,1)],[(0,77,2),(2,76,1)],[(0,74,1.5),(1.5,76,.5),(2,77,1)],[(0,72,3)],[(0,70,1),(1,74,1),(2,79,1)],[(0,77,1),(1,76,1),(2,74,1)],[(0,72,3)],[(1,67,1),(2,70,1)],
   [(0,72,2),(2,69,1)],[(0,81,2),(2,79,1)],[(0,77,1.5),(1.5,79,.5),(2,81,1)],[(0,80,2),(2,77,1)],[(0,77,1),(1,76,1),(2,74,1)],[(0,78,2),(2,81,1)],[(0,79,1.5),(1.5,77,.5),(2,74,1)],[(0,76,3)]]
for b in range(bars):
    sec=b//16; root,ch=F_[b%16]; at=b*3*beat; o=wire if sec==0 else full
    add(o,bs(root),at,.30); [add(o,cel(m-0,.5),at+k*beat+r.normal(0,.006),.05,.3*(-1)**i) for k in(1,2) for i,m in enumerate(ch)]
    if sec>=1: [add(o,vln(m-(12 if m>62 else 0),3*beat+.25),at,.045,(-.5,0,.5)[i]) for i,m in enumerate(ch)]
    for q,m,d in T[b%16]:
        if b==47: continue   # it was taken off before the end
        if sec==0: add(o,vln(m,d*beat+.12,.007),at+q*beat,.13)
        elif sec==1: add(o,clar(m-12 if b%16<8 else m,d*beat+.06),at+q*beat,.085,.15); (b%16>=8) and add(o,cel(m+12),at+q*beat,.05,-.4)
        else: add(o,vln(m,d*beat+.14,.006),at+q*beat,.14,-.1); add(o,vln(m-5 if b%4 else m-3,d*beat+.14),at+q*beat,0.0); add(o,cel(m+12),at+q*beat,.05,.4)
for c in(0,1): wire[:,c]=np.tanh(2.2*bp(wire.mean(1),380,2900))*.55
x=np.arange(len(wire))/R; g=(x<16*3*beat+.3)*np.minimum(1,x/1.)*np.minimum(1,np.maximum(0,(16*3*beat+.3-x)/1.5)); h=bp(r.normal(0,1,len(x)),900,5200)*(.022+.010*np.sin(2*np.pi*.13*x)); cr=(r.random(len(x))<7/R)*r.uniform(-1,1,len(x)); h=h+lp(cr,5000)*.7
wire+= (h*(.35+.65*g))[:,None]*.55
ir=r.normal(0,1,(int(1.8*R),2))*np.exp(-np.arange(int(1.8*R))/R*3.2)[:,None]; ir=sosfilt(butter(2,3800,fs=R,output='sos'),ir,axis=0); ir/=np.sqrt((ir**2).sum(0))
wet=np.stack([fftconvolve(full[:,c],ir[:,c])[:len(full)] for c in(0,1)],1); y=full+.3*wet+wire; y[:len(y)-N]+=y[N:]; y=y[:N]; y=np.tanh(y/np.abs(y).max()*1.3)
save('/tmp/work/harbour.wav',y,2); subprocess.run(['ffmpeg','-loglevel','error','-y','-i','/tmp/work/harbour.wav','-af','loudnorm=I=-20:TP=-2','-ar','44100','-c:a','libvorbis','-q:a','3',A+'harbour.ogg'],check=True)
