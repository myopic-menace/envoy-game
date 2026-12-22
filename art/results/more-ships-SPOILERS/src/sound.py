import numpy as np, wave, subprocess
from scipy.signal import butter,sosfilt,fftconvolve
A='/home/user/envoy-game/game-SPOILERS/audio/'; R=44100
def save(p,x,ch=1):
    x=x/np.abs(x).max()*.8; d=(x*32767).astype('<i2'); w=wave.open(p,'w'); w.setnchannels(ch); w.setsampwidth(2); w.setframerate(R); w.writeframes(d.tobytes()); w.close()
def t(d): return np.arange(int(d*R))/R
# deep-sea speech: a bubble; robots: a warm two-tone relay; the far one: a rubbed glass
x=t(.105); f=260+330*(x/.105)**1.6; ph=2*np.pi*np.cumsum(f)/R; b=np.sin(ph)*np.sin(np.pi*x/.105)**.7+.25*np.sin(2.01*ph)*np.exp(-x*40); save(A+'voice_b.wav',b)
x=t(.1); s=sum(np.sin(2*np.pi*330*k*x+k)/k**1.7 for k in (1,2,3,5)); s*=np.minimum(1,x/.004)*np.exp(-x*22); s+=.18*np.random.default_rng(1).normal(0,1,len(x))*np.exp(-x*700); save(A+'voice_m.wav',s)
x=t(.16); g=sum(a*np.sin(2*np.pi*f*x) for f,a in((523,1),(526,.6),(1408,.35),(2610,.12))); save(A+'voice_l.wav',g*np.minimum(1,x/.02)*np.exp(-x*17)*np.minimum(1,(.16-x)/.02))
# music: a slow sea waltz that never quite lands
beat=60/78.; bars=32; L=bars*3*beat; N=int(L*R); out=np.zeros((N+R*6,2)); r=np.random.default_rng(5)
hz=lambda m:440*2**((m-69)/12)
def add(y,at,g,pan=0):
    i=int(at*R); j=min(len(out),i+len(y)); y=y[:j-i]; out[i:j,0]+=y*g*np.sqrt((1-pan)/2); out[i:j,1]+=y*g*np.sqrt((1+pan)/2)
def pluck(m,d=2.2): x=t(d); f=hz(m); return (np.sin(2*np.pi*f*x+1.3*np.exp(-x*7)*np.sin(2*np.pi*f*3.99*x))+.22*np.sin(2*np.pi*f*2*x)*np.exp(-x*4))*np.exp(-x*2.5)*np.minimum(1,x/.004)
def pad(ms,d): 
    x=t(d); e=np.minimum(1,x/1.3)*np.minimum(1,(d-x)/1.1); y=sum(np.sin(2*np.pi*hz(m)*(1+q)*x+m+.5*np.sin(2*np.pi*.17*x+m)) for m in ms for q in(-.002,.0017)); return y*e
def bass(m,d=1.8): x=t(d); return np.sin(2*np.pi*hz(m)*x)*np.exp(-x*1.7)*np.minimum(1,x/.02)
C=[(38,[57,62,66,69]),(40,[56,59,64,68]),(35,[54,59,62,66]),(43,[55,59,62,66]),(38,[57,62,66,69]),(42,[54,57,61,64]),(43,[55,59,62,69]),(45,[55,57,61,64])]
mel=[[78,None,76],[80,None,73],[74,None,78],[76,74,None],[81,None,78],[73,None,76],[74,76,78],[76,None,None]]
for b in range(bars):
    root,ch=C[b%8]; at=b*3*beat; sec=b//8
    if b%1==0: add(pad(ch[:3],3*beat+1.6),at,.050,(-.3,.3)[b%2])
    add(bass(root),at,.30); 
    for k in(1,2): 
        for q in ch[1+k%2:]: add(pluck(q,1.2),at+k*beat+r.normal(0,.006),.055,.25*(-1)**k)
    if sec!=0 or b>=4:
        for k,m in enumerate(mel[b%8]):
            if m is None: continue
            if sec==2: m-=12
            add(pluck(m,2.6),at+k*beat+r.normal(0,.008),.17,.1)
    if sec==3:
        m=mel[b%8][0]; add(pluck(m+12,2),at+1.5*beat,.05,-.5)
    if r.random()<.6: # a bubble going by
        x=t(.16); f=500+900*x/.16; add(np.sin(2*np.pi*np.cumsum(f)/R)*np.sin(np.pi*x/.16),at+r.uniform(0,3*beat),.030,r.uniform(-.8,.8))
ir=r.normal(0,1,(int(2.6*R),2))*np.exp(-np.arange(int(2.6*R))/R*2.4)[:,None]; ir=sosfilt(butter(2,2600,fs=R,output='sos'),ir,axis=0); ir/=np.sqrt((ir**2).sum(0))
wet=np.stack([fftconvolve(out[:,c],ir[:,c])[:len(out)] for c in(0,1)],1); y=out+.38*wet; y[:len(y)-N]+=y[N:]; y=y[:N]; y=sosfilt(butter(1,7500,fs=R,output='sos'),y,axis=0)
y=np.tanh(y/np.abs(y).max()*1.3); save('/tmp/work/reach.wav',y,2)
subprocess.run(['ffmpeg','-loglevel','error','-y','-i','/tmp/work/reach.wav','-af','loudnorm=I=-20:TP=-2','-ar','44100','-c:a','libvorbis','-q:a','3',A+'reach.ogg'],check=True)
