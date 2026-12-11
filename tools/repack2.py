import struct, sys, hashlib
src, out = sys.argv[1], sys.argv[2]
repl = {}
for a in sys.argv[3:]:
    k, v = a.split('=', 1); repl[k] = open(v, 'rb').read()
data = open(src, 'rb').read()
sz = struct.unpack('<Q', data[-12:-4])[0]; start = len(data) - 12 - sz
p = start
magic, ver, maj, mnr, pat, flags, fbase = struct.unpack('<4sIIIIIQ', data[p:p + 32]); p += 32
reserved = data[p:p + 64]; p += 64
n = struct.unpack('<I', data[p:p + 4])[0]; p += 4
ents = []
for i in range(n):
    l = struct.unpack('<I', data[p:p + 4])[0]; p += 4
    raw = data[p:p + l]; path = raw.rstrip(b'\0').decode(); p += l
    off, size = struct.unpack('<QQ', data[p:p + 16]); p += 16
    md5 = data[p:p + 16]; p += 16
    fl = struct.unpack('<I', data[p:p + 4])[0]; p += 4
    ents.append([raw, path, off, size, md5, fl])
base = start + fbase
used = set()
# directory size is unchanged (same paths), so file data starts at the same relative base
blobs = []
cur = 0
dirb = b''
for raw, path, off, size, md5, fl in ents:
    key = path.replace('res://', '')
    if key in repl:
        path = key
        b = repl[path]; used.add(path); md5 = hashlib.md5(b).digest()
    else:
        b = data[base + off:base + off + size]
    pad = (-cur) % 32
    blobs.append(b'\0' * pad + b); cur += pad
    dirb += struct.pack('<I', len(raw)) + raw + struct.pack('<QQ', cur, len(b)) + md5 + struct.pack('<I', fl)
    cur += len(b)
# files the original did not have are appended as new entries
for path in sorted(set(repl) - used):
    raw = path.encode(); raw += b'\0' * ((-len(raw)) % 4)
    b = repl[path]; md5 = hashlib.md5(b).digest()
    pad = (-cur) % 32
    blobs.append(b'\0' * pad + b); cur += pad
    dirb += struct.pack('<I', len(raw)) + raw + struct.pack('<QQ', cur, len(b)) + md5 + struct.pack('<I', 0)
    cur += len(b); n += 1; used.add(path)
head = struct.pack('<4sIIIIIQ', magic, ver, maj, mnr, pat, flags, 0) + reserved + struct.pack('<I', n)
fb = len(head) + len(dirb)
fb += (-fb) % 32
head = struct.pack('<4sIIIIIQ', magic, ver, maj, mnr, pat, flags, fb) + reserved + struct.pack('<I', n)
pck = head + dirb
pck += b'\0' * (fb - len(pck)) + b''.join(blobs)
pck += b'\0' * ((-len(pck)) % 8)
outb = data[:start] + pck + struct.pack('<Q', len(pck)) + b'GDPC'
open(out, 'wb').write(outb)
print('entries', n, 'replaced or added', sorted(used), 'size', len(outb))
