import numpy as np, sys, subprocess
src=open('/tmp/work/snd.py').read().split('# deep-sea')[0]; exec(src)
# the Happened speak in struck plates
x=t(.13); s=sum(a*np.sin(2*np.pi*392*k*x+k)*np.exp(-x*(16+9*k)) for k,a in((1,1),(1.52,.55),(2.41,.45),(3.9,.25),(5.7,.12))); save(A+'voice_e.wav',s*np.minimum(1,x/.002)*np.minimum(1,(.13-x)/.02))
# music: two notes over and over, with a gap where the third ought to be. In the last part it comes.
beat=60/92.; bars=40; r=np.random.default_rng(12); N=int(bars*4*beat*R); out=np.zeros((N+R*7,2)); hz=lambda m:440*2**((m-69)/12)
def add(y,at,g,pan=0):
    i=int(max(0,at)*R); j=min(len(out),i+len(y)); y=y[:j-i]; out[i:j,0]+=y*g*np.sqrt((1-pan)/2); out[i:j,1]+=y*g*np.sqrt((1+pan)/2)
def bar_(m,d=2.4,h=1.): x=t(d); f=hz(m); y=sum(a*np.sin(2*np.pi*f*k*x)*np.exp(-x*q) for k,a,q in((1,1,1.9),(1.004,.5,2.1),(2.76,.30*h,5),(5.40,.13*h,10),(8.9,.05*h,18))); return y*np.minimum(1,x/.002)*np.minimum(1,(d-x)/.05)
def gong(m,d=6): x=t(d); f=hz(m); return sum(a*np.sin(2*np.pi*f*k*x+k)*np.exp(-x*q) for k,a,q in((1,1,.6),(1.012,.7,.7),(1.51,.35,1.1),(2.03,.4,1.2),(2.74,.2,2)))*np.minimum(1,x/.03)*np.minimum(1,(d-x)/.4)
def hum(ms,d): x=t(d); e=np.minimum(1,x/1.6)*np.minimum(1,(d-x)/1.6); return sum(np.sin(2*np.pi*hz(m)*(1+q)*x+.6*np.sin(2*np.pi*.21*x+m))+.25*np.sin(2*np.pi*2*hz(m)*x) for m in ms for q in(-.0018,.0016))*e
def thunder(d=5): x=t(d); y=sosfilt(butter(2,[35,170],btype='band',fs=R,output='sos'),r.normal(0,1,len(x))); y/=np.abs(y).max(); return y*(np.exp(-x*.9)+.5*np.exp(-((x-1.3)/.5)**2))*np.minimum(1,x/.25)*np.minimum(1,(d-x)/1)
H=[(38,[57,62,64]),(38,[57,62,64]),(43,[55,59,62]),(36,[55,60,64]),(38,[57,62,65]),(41,[57,60,65]),(43,[55,59,62]),(45,[57,61,64])]
ost=[[69,None,74,None,69,None,74,76],[None,74,69,None,72,None,74,None]]
tune=[[(0,81),(1.5,79),(2,76)],[(0,74),(3,76)],[(0,79),(1.5,76),(2,74)],[(0,72),(2,76)],[(0,81),(1,84),(2,81)],[(0,79),(2,77)],[(0,79),(1.5,81),(2,83)],[(0,85),(2,81)]]
for b in range(bars):
    sec=b//8; root,ch=H[b%8]; at=b*4*beat
    if b%2==0: add(gong(root),at,.20)
    add(hum(ch,4*beat+1.6),at,.022,(-.35,.35)[b%2])
    # the hum in the field: A, D, and a gap
    add(bar_(69),at,.085,-.35); add(bar_(74),at+beat,.085,.05)
    if sec==4: add(bar_(78 if b%8 in(0,1,6) else 76 if b%8 in(3,7) else 77 if b%8 in(4,5) else 79),at+2*beat,.13,.4)
    if sec>=1:
        for k,m in enumerate(ost[b%2]):
            if m: m=min((q+12*o for q in ch for o in(0,1,2)),key=lambda z:abs(z-m)); add(bar_(m,1.1,.6),at+k*beat/2+r.normal(0,.005),.032+.012*(k%4==0),.55*(-1)**k)
    if sec in(2,4) or (sec==1 and b%8>=4):
        for q,m in tune[b%8]: add(bar_(m-(12 if sec==1 else 0),2.8),at+q*beat+r.normal(0,.006),.095,.15); 
    if sec==3:
        for q,m in tune[b%8][:1]: add(bar_(m+12,2,.4),at+(q+2.5)*beat,.045,-.5)
    if b%8==5 or (sec==3 and b%4==1): add(thunder(),at+beat,.16,r.uniform(-.5,.5))
ir=r.normal(0,1,(int(3*R),2))*np.exp(-np.arange(int(3*R))/R*2.0)[:,None]; ir=sosfilt(butter(2,3400,fs=R,output='sos'),ir,axis=0); ir/=np.sqrt((ir**2).sum(0))
wet=np.stack([fftconvolve(out[:,c],ir[:,c])[:len(out)] for c in(0,1)],1); y=out+.36*wet; y[:len(y)-N]+=y[N:]; y=y[:N]; y=sosfilt(butter(1,7000,fs=R,output='sos'),y,axis=0); y=np.tanh(y/np.abs(y).max()*1.3)
save('/tmp/work/clinker.wav',y,2); subprocess.run(['ffmpeg','-loglevel','error','-y','-i','/tmp/work/clinker.wav','-af','loudnorm=I=-20:TP=-2','-ar','44100','-c:a','libvorbis','-q:a','3',A+'clinker.ogg'],check=True)
