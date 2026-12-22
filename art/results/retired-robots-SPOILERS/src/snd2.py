import numpy as np, sys
sys.argv=['x']; src=open('/tmp/work/snd.py').read().split('# deep-sea')[0]; exec(src)
import subprocess
beat=60/104.; r=np.random.default_rng(8); bars=48; N=int(bars*3*beat*R); out=np.zeros((N+R*5,2)); hz=lambda m:440*2**((m-69)/12)
def add(y,at,g,pan=0):
    i=int(at*R); j=min(len(out),i+len(y)); y=y[:j-i]; out[i:j,0]+=y*g*np.sqrt((1-pan)/2); out[i:j,1]+=y*g*np.sqrt((1+pan)/2)
def brass(m,d,br=5,vib=0): # soft horn: partials that open and close
    x=t(d); f=hz(m)*(1+vib*.004*np.sin(2*np.pi*5.2*x)*np.minimum(1,x/.4)); ph=2*np.pi*np.cumsum(f*np.ones_like(x))/R; e=np.minimum(1,x/.045)*np.minimum(1,(d-x)/.10); y=sum(np.sin(k*ph)*e**(1+.45*k)/k**1.25 for k in range(1,br+1)); return y*e
def reed(m,d): 
    x=t(d); f=hz(m)*(1+.0035*np.sin(2*np.pi*5*x)*np.minimum(1,x/.35)); ph=2*np.pi*np.cumsum(f)/R; e=np.minimum(1,x/.04)*np.minimum(1,(d-x)/.09); return (np.sin(ph)+.32*np.sin(3*ph)+.12*np.sin(5*ph))*e
def bell(m,d=1.6): x=t(d); f=hz(m); return (np.sin(2*np.pi*f*x)+.4*np.sin(2*np.pi*f*2.76*x)*np.exp(-x*5))*np.exp(-x*3.2)
F_=[(41,[60,65,69]),(41,[60,65,69]),(46,[58,62,65]),(41,[60,65,69]),(43,[58,62,67]),(36,[58,64,67]),(41,[60,65,69]),(36,[58,64,67]),(41,[60,65,69]),(45,[57,61,64]),(38,[57,62,65]),(46,[58,62,65]),(41,[60,65,69]),(36,[58,64,67]),(41,[60,65,69]),(41,[60,65,69])]
Mel=[[(72,2),(69,1)],[(72,2),(77,1)],[(74,2),(70,1)],[(72,3)],[(70,1),(74,1),(72,1)],[(70,2),(67,1)],[(69,1),(70,1),(72,1)],[(67,3)],[(72,2),(69,1)],[(73,2),(76,1)],[(77,2),(74,1)],[(70,1),(72,1),(74,1)],[(72,2),(69,1)],[(70,1),(69,1),(67,1)],[(65,3)],[]]
for b in range(bars):
    sec=b//16; root,ch=F_[b%16]; at=b*3*beat; hum=lambda:r.normal(0,.010)
    early=-.18*beat if b==0 else 0
    add(brass(root if b%2==0 else root+(7 if root<43 else -5),beat*1.1,6),max(0,at+early+hum()),.17,-.35)
    for k in(1,2):
        for i,q in enumerate(ch): add(brass(q,beat*.42,3),at+k*beat+hum(),.042,.35-.2*i)
    p=at
    for m,d in Mel[b%16]:
        if sec==0: add(reed(m,d*beat*.94),p+hum(),.10,.12)
        elif sec==1: add(brass(m-12,d*beat*.95,5,1),p+hum(),.12,-.1); add(bell(m+12),p,.022,.55)
        else: add(reed(m,d*beat*.94),p+hum(),.085,.15); add(brass(m-5 if (m-5)%12 in(0,2,4,5,7,9,10) else m-4,d*beat*.94,4,1),p+hum(),.060,-.2); add(bell(m+12),p,.018,.55)
        p+=d*beat
    if sec>0 and b%4==3: add(bell(89),at+2*beat,.03,.6)
ir=r.normal(0,1,(int(1.7*R),2))*np.exp(-np.arange(int(1.7*R))/R*3.6)[:,None]; ir=sosfilt(butter(2,3200,fs=R,output='sos'),ir,axis=0); ir/=np.sqrt((ir**2).sum(0))
wet=np.stack([fftconvolve(out[:,c],ir[:,c])[:len(out)] for c in(0,1)],1); y=out+.30*wet; y[:len(y)-N]+=y[N:]; y=y[:N]; y=sosfilt(butter(2,5200,fs=R,output='sos'),y,axis=0); y=np.tanh(y/np.abs(y).max()*1.3)
save('/tmp/work/weekend.wav',y,2); subprocess.run(['ffmpeg','-loglevel','error','-y','-i','/tmp/work/weekend.wav','-af','loudnorm=I=-20:TP=-2','-ar','44100','-c:a','libvorbis','-q:a','3',A+'weekend.ogg'],check=True)
