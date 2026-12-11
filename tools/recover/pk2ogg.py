import struct,sys
def crc_table():
    t=[]
    for i in range(256):
        r=i<<24
        for _ in range(8): r=((r<<1)^0x04C11DB7)&0xffffffff if r&0x80000000 else (r<<1)&0xffffffff
        t.append(r)
    return t
T=crc_table()
def crc(b):
    c=0
    for x in b: c=((c<<8)&0xffffffff)^T[((c>>24)^x)&0xff]
    return c
def page(pkts,gran,seq,flags,serial=0x454e5659):
    segs=[];body=b''
    for p in pkts:
        n=len(p)
        while n>=255: segs.append(255); n-=255
        segs.append(n); body+=p
    assert len(segs)<=255
    h=struct.pack('<4sBBqIIIB',b'OggS',0,flags,gran,serial,seq,0,len(segs))+bytes(segs)
    pg=h+body; c=crc(pg); return pg[:22]+struct.pack('<I',c)+pg[26:]
for f in sys.argv[1:]:
    b=open(f,'rb').read(); p=0
    n=struct.unpack('<I',b[p:p+4])[0]; p+=4; out=b''
    for i in range(n):
        g,k=struct.unpack('<qI',b[p:p+12]); p+=12; pk=[]
        for _ in range(k):
            l=struct.unpack('<I',b[p:p+4])[0]; p+=4; pk.append(b[p:p+l]); p+=l
        fl=(2 if i==0 else 0)|(4 if i==n-1 else 0)
        out+=page(pk,g,i,fl)
    open(f[:-3],'wb').write(out); print(f[:-3],len(out))
