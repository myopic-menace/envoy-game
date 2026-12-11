import struct,sys,wave
DQ=[[round(s*q) for q in (0.75,-0.75,2.5,-2.5,4.5,-4.5,7,-7)] for s in [round(pow(i+1,2.75)) for i in range(16)]]
def clamp(v):return -32768 if v<-32768 else 32767 if v>32767 else v
def dec(b):
    assert b[:4]==b'qoaf'; total=struct.unpack('>I',b[4:8])[0]; p=8; out=[];ch=sr=0
    while p<len(b) and sum(len(o) for o in out[:1])<total:
        h=struct.unpack('>Q',b[p:p+8])[0]; p+=8
        ch=h>>56; sr=(h>>32)&0xffffff; fs=(h>>16)&0xffff
        if not out: out=[[] for _ in range(ch)]
        hist=[];wts=[]
        for c in range(ch):
            hv=struct.unpack('>Q',b[p:p+8])[0]; wv=struct.unpack('>Q',b[p+8:p+16])[0]; p+=16
            hist.append([struct.unpack('>h',struct.pack('>H',(hv>>(48-16*i))&0xffff))[0] for i in range(4)])
            wts.append([struct.unpack('>h',struct.pack('>H',(wv>>(48-16*i))&0xffff))[0] for i in range(4)])
        slices=(fs+19)//20
        for s in range(slices):
            for c in range(ch):
                sl=struct.unpack('>Q',b[p:p+8])[0]; p+=8
                sf=sl>>60; n=min(20,fs-s*20)
                for i in range(n):
                    q=(sl>>(57-3*i))&7
                    pred=sum(hist[c][k]*wts[c][k] for k in range(4))>>13
                    r=DQ[sf][q]; v=clamp(pred+r)
                    delta=r>>4
                    for k in range(4): wts[c][k]+= -delta if hist[c][k]<0 else delta
                    hist[c]=hist[c][1:]+[v]; out[c].append(v)
    n=min(total,len(out[0]))
    return ch,sr,[[o[i] for o in out] for i in range(n)]
for f in sys.argv[1:]:
    ch,sr,fr=dec(open(f,'rb').read())
    w=wave.open(f[:-4],'wb'); w.setnchannels(ch); w.setsampwidth(2); w.setframerate(sr)
    w.writeframes(b''.join(struct.pack('<%dh'%ch,*x) for x in fr)); w.close()
    print(f[:-4],ch,sr,len(fr))
