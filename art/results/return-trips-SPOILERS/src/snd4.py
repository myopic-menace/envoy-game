import numpy as np, subprocess, json
src=open('/tmp/work/snd.py').read().split('# deep-sea')[0]; exec(src)
hz=lambda m:440*2**((m-69)/12)
def brass(m,d,br=5,vib=0):
    x=t(d); f=hz(m)*(1+vib*.004*np.sin(2*np.pi*5.2*x)*np.minimum(1,x/.4)); ph=2*np.pi*np.cumsum(f*np.ones_like(x))/R; e=np.minimum(1,x/.035)*np.minimum(1,(d-x)/.10); y=sum(np.sin(k*ph)*e**(1+.45*k)/k**1.25 for k in range(1,br+1)); return y*e
def reed(m,d):
    x=t(d); f=hz(m)*(1+.0035*np.sin(2*np.pi*5*x)*np.minimum(1,x/.35)); ph=2*np.pi*np.cumsum(f)/R; e=np.minimum(1,x/.035)*np.minimum(1,(d-x)/.09); return (np.sin(ph)+.32*np.sin(3*ph)+.12*np.sin(5*ph))*e
def bell(m,d=1.6): x=t(d); f=hz(m); return (np.sin(2*np.pi*f*x)+.4*np.sin(2*np.pi*f*2.76*x)*np.exp(-x*5))*np.exp(-x*3.2)
rr=np.random.default_rng(3)
def drum(d=.22,f=90,n=.5):
    x=t(d); return np.sin(2*np.pi*(f*x+18*(1-np.exp(-x*30))/30*3))*np.exp(-x*17)+n*rr.normal(0,1,len(x))*np.exp(-x*42)
def brush(d=.12): x=t(d); y=rr.normal(0,1,len(x)); y=sosfilt(butter(2,[1800,6500],btype='band',fs=R,output='sos'),y); return y*np.exp(-x*34)*np.minimum(1,x/.004)
def stick(): x=t(.05); return (np.sin(2*np.pi*1900*x)+.6*np.sin(2*np.pi*2700*x))*np.exp(-x*110)
def finish(out,N,name,wet=.28,lp=6000):
    r=np.random.default_rng(4); L=int(1.8*R)
    ir=r.normal(0,1,(L,2))*np.exp(-np.arange(L)/R*3.2)[:,None]; ir=sosfilt(butter(2,3400,fs=R,output='sos'),ir,axis=0); ir/=np.sqrt((ir**2).sum(0))
    w=np.stack([fftconvolve(out[:,c],ir[:,c])[:len(out)] for c in(0,1)],1); y=out+wet*w; y=sosfilt(butter(2,lp,fs=R,output='sos'),y[:N],axis=0); y=np.tanh(y/np.abs(y).max()*1.3); y[-int(.4*R):]*=np.linspace(1,0,int(.4*R))[:,None]
    save('/tmp/work/%s.wav'%name,y,2); subprocess.run(['ffmpeg','-loglevel','error','-y','-i','/tmp/work/%s.wav'%name,'-af','loudnorm=I=-18:TP=-2','-ar','44100','-c:a','libvorbis','-q:a','3',A+name+'.ogg'],check=True)
class Song:
    def __init__(s,bpm,beats,tail=2.2): s.b=60/bpm; s.N=int((beats*s.b+tail)*R); s.out=np.zeros((s.N+R*6,2)); s.h=np.random.default_rng(9)
    def add(s,y,beat,g,pan=0,hum=.006):
        at=max(0,beat*s.b+s.h.normal(0,hum)); i=int(at*R); j=min(len(s.out),i+len(y)); y=y[:j-i]; s.out[i:j,0]+=y*g*np.sqrt((1-pan)/2); s.out[i:j,1]+=y*g*np.sqrt((1+pan)/2)
charts={}
# --- the waltz: the town's own tune
s=Song(126,17*3)
F_=[(41,[60,65,69]),(41,[60,65,69]),(46,[58,62,65]),(41,[60,65,69]),(43,[58,62,67]),(36,[58,64,67]),(41,[60,65,69]),(36,[58,64,67]),(41,[60,65,69]),(45,[57,61,64]),(38,[57,62,65]),(46,[58,62,65]),(41,[60,65,69]),(36,[58,64,67]),(41,[60,65,69]),(41,[60,65,69])]
Mel=[[(72,2),(69,1)],[(72,2),(77,1)],[(74,2),(70,1)],[(72,3)],[(70,1),(74,1),(72,1)],[(70,2),(67,1)],[(69,1),(70,1),(72,1)],[(67,3)],[(72,2),(69,1)],[(73,2),(76,1)],[(77,2),(74,1)],[(70,1),(72,1),(74,1)],[(72,2),(69,1)],[(70,1),(69,1),(67,1)],[(65,3)],[]]
for k in range(3): s.add(stick(),k,.10,.2,0)
for b in range(16):
    at=3+b*3; root,ch=F_[b]
    s.add(brass(root if b%2==0 else root+(7 if root<43 else -5),s.b*1.1,6),at-(.12 if b==0 else 0),.18,-.35); s.add(drum(),at,.09,-.1)
    if b<15:
        for k in(1,2):
            s.add(brush(),at+k,.05,.3)
            for i,q in enumerate(ch): s.add(brass(q,s.b*.42,3),at+k,.042,.35-.2*i)
    p=at
    for m,d in Mel[b]:
        s.add(reed(m,d*s.b*.94),p,.11,.12)
        if b>=8: s.add(brass(m-12,d*s.b*.94,4,1),p,.06,-.2)
        p+=d
s.add(brass(41,s.b*2.6,6),3+45,.18,-.3); [s.add(brass(q,s.b*2.6,4),3+45,.05,0) for q in(60,65,69)]
finish(s.out,s.N,'band_waltz')
charts['waltz']=(126,3,[3+3*b+k for b,ks in enumerate([(0,),(0,),(0,),(0,2),(0,),(0,),(0,1,2),(0,),(0,2),(0,2),(0,2),(0,1,2),(0,),(0,1,2),(0,),(0,)]) for k in ks],17*3)
# --- the march
s=Song(108,14*4); B=[(46,[58,62,65]),(41,[57,60,65]),(46,[58,62,65]),(41,[57,60,63]),(46,[58,62,65]),(39,[58,63,67]),(41,[57,60,63]),(46,[58,62,65]),(43,[58,62,67]),(38,[57,62,65]),(39,[58,63,67]),(41,[57,60,63])]
T=[[(70,1),(70,.5),(72,.5),(74,1),(70,1)],[(72,1),(69,1),(65,2)],[(70,1),(70,.5),(72,.5),(74,1),(77,1)],[(75,1.5),(74,.5),(72,2)],[(77,1),(74,1),(70,1),(74,1)],[(79,1.5),(77,.5),(75,1),(72,1)],[(74,1),(72,.5),(70,.5),(69,1),(72,1)],[(70,3)],[(70,.5),(72,.5),(74,1),(79,2)],[(77,.5),(76,.5),(77,1),(74,2)],[(75,.5),(77,.5),(79,1),(82,1),(79,1)],[(77,1),(75,1),(72,1),(69,1)]]
order=list(range(12))+[7]
for k in range(4): s.add(stick(),k,.10,.2,0)
for b,q in enumerate(order):
    at=4+b*4; root,ch=B[q]; last=b==12
    for k in(0,2):
        if last and k: break
        s.add(brass(root if k==0 else root+(7 if root<42 else -5),s.b*.8,6),at+k,.19,-.35); s.add(drum(.25,80,.4),at+k,.13,-.1)
    for k in(1,3):
        if last: break
        for i,m in enumerate(ch): s.add(brass(m,s.b*.38,3),at+k,.05,.35-.2*i)
        s.add(brush(.1),at+k,.09,.25)
        if b%4==3: s.add(brush(.08),at+k+.5,.06,.25)
    p=at
    for m,d in ([(70,1),(77,1),(82,1.8)] if last else T[q]):
        s.add(brass(m,d*s.b*.9,6),p,.10,.05); s.add(reed(m+(0 if b<8 else 12),d*s.b*.9),p,.05,.4); p+=d
finish(s.out,s.N,'band_march')
pat=[(0,2),(0,2),(0,2),(0,1,2),(0,2),(0,2),(0,1,2,3),(0,),(1,3),(1,3),(1,3),(0,1,2,3),(0,1,2)]
charts['march']=(108,4,[4+4*b+k for b,ks in enumerate(pat) for k in ks],14*4)
# --- the slow air: it goes up, and it waits, and it comes down
s=Song(63,13*3,3.5); C_=[(43,[55,59,62]),(43,[55,59,62]),(36,[55,60,64]),(43,[55,59,62]),(40,[55,59,64]),(36,[55,60,64]),(38,[54,57,62]),(38,[54,57,62]),(43,[55,59,62]),(40,[55,59,64]),(38,[54,57,60]),(43,[55,59,62])]
S=[[(67,1),(69,1),(71,1)],[(74,3)],[(76,1),(74,1),(72,1)],[(71,3)],[(67,1),(71,1),(74,1)],[(79,3)],[(78,1.5),(76,.5),(74,1)],[(69,3)],[(67,1),(69,1),(71,1)],[(79,2),(76,1)],[(74,1),(71,1),(69,1)],[(67,3)]]
for k in range(3): s.add(stick(),k,.05,.2,0)
for b in range(12):
    at=3+b*3; root,ch=C_[b]
    s.add(brass(root,s.b*2.9,4),at,.12,-.3,.012)
    for i,m in enumerate(ch): s.add(brass(m,s.b*2.8,2),at+.04*i,.032,.3-.25*i,.01)
    p=at
    for m,d in S[b]:
        s.add(reed(m,d*s.b*1.0),p,.10,.1,.008)
        if b>=8: s.add(brass(m-12,d*s.b*.98,4,1),p,.07,-.2,.01)
        p+=d
finish(s.out,s.N,'band_slowair',.42,5200)
charts['slowair']=(63,3,[3+3*b+k for b,ks in enumerate([(0,),(0,2),(0,),(0,),(0,),(0,2),(0,),(0,),(0,),(0,2),(0,),(0,2)]) for k in ks],13*3)
# the triangle itself, and a struck crystal
x=t(1.5); y=sum(a*np.sin(2*np.pi*f*x+f)*np.exp(-x*q) for f,a,q in((2790,1,3.2),(4180,.6,4.5),(5960,.45,6),(7350,.3,9),(9100,.18,14))); y*=np.minimum(1,x/.001)*np.minimum(1,(1.5-x)/.2); save(A+'tri.wav',y)
x=t(1.6); f=440; y=sum(a*np.sin(2*np.pi*f*k*x)*np.exp(-x*q) for k,a,q in((1,1,2.2),(1.004,.5,2.4),(2.76,.28,5),(5.4,.12,10))); y*=np.minimum(1,x/.002)*np.minimum(1,(1.6-x)/.2); save(A+'crystal.wav',y)
x=t(.34); n=np.random.default_rng(2).normal(0,1,len(x)); y=sosfilt(butter(2,[500,2600],btype='band',fs=R,output='sos'),n)*np.exp(-x*13)*np.minimum(1,x/.02); y/=np.abs(y).max(); y+=.6*np.sin(2*np.pi*(700*x-500*x*x))*np.exp(-x*16); save(A+'spill.wav',y)
for k,v in charts.items(): print(k,len(v[2]),v)
