import struct,sys,os
src,out=sys.argv[1],sys.argv[2]
data=open(src,'rb').read()
start=0 if data[:4]==b'GDPC' else len(data)-12-struct.unpack('<Q',data[-12:-4])[0]
p=start
magic,ver,maj,mnr,pat,flags,fbase=struct.unpack('<4sIIIIIQ',data[p:p+32]); p+=32
p+=16*4
n=struct.unpack('<I',data[p:p+4])[0]; p+=4
ents=[]
for i in range(n):
    l=struct.unpack('<I',data[p:p+4])[0]; p+=4
    path=data[p:p+l].rstrip(b'\0').decode(); p+=l
    off,size=struct.unpack('<QQ',data[p:p+16]); p+=16
    p+=16
    fl=struct.unpack('<I',data[p:p+4])[0]; p+=4
    ents.append((path,off,size,fl))
base=start+fbase if flags&2 else fbase
for path,off,size,fl in ents:
    rel=path.replace('res://','')
    d=os.path.join(out,rel); os.makedirs(os.path.dirname(d),exist_ok=True)
    open(d,'wb').write(data[base+off:base+off+size])
print(n,'files; flags',set(e[3] for e in ents))
