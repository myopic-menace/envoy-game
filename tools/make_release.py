#!/usr/bin/env python3
"""Make Envoy-<version>-Linux.zip from a fresh Godot pack.

    godot --headless --path game-SPOILERS --export-pack Linux /tmp/envoy.pck
    python3 tools/make_release.py <runner> /tmp/envoy.pck 1.3.6 <out dir>

<runner> is any Godot 4.4.1 Linux release export template, or the Envoy.x86_64 of an earlier
release (its old embedded pack is cut off first). The new pack is embedded in the copy, so the
zip holds one self-contained Envoy.x86_64 plus the installer, README and Steam art from
tools/release/. The script then lists the zip and checks the embedded pack's header.
"""
import os, shutil, struct, sys, zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
REL_FILEBASE = 1 << 1


def strip_pack(exe: bytes) -> bytes:
    """Return the engine without an embedded pack (unchanged if it has none)."""
    if exe[-4:] != b'GDPC':
        return exe
    size = struct.unpack('<Q', exe[-12:-4])[0]
    start = len(exe) - 12 - size
    if exe[start:start + 4] != b'GDPC':
        sys.exit('runner footer does not point at a pack')
    return exe[:start]


def embed(engine: bytes, pck: bytes) -> bytes:
    if pck[:4] != b'GDPC':
        sys.exit('not a Godot pack')
    magic, ver, maj, mnr, pat, flags, fbase = struct.unpack('<4sIIIIIQ', pck[:32])
    if ver != 2 or (maj, mnr) != (4, 4):
        sys.exit('pack is format %d from Godot %d.%d; expected 2 from 4.4' % (ver, maj, mnr))
    # A standalone pack's file base is from its own start; flag it relative so it still holds
    # once the pack sits after the engine.
    pck = pck[:20] + struct.pack('<I', flags | REL_FILEBASE) + pck[24:]
    pad = (-len(engine)) % 8
    body = engine + b'\0' * pad + pck
    return body + struct.pack('<Q', len(pck)) + b'GDPC'


def main():
    if len(sys.argv) != 5:
        sys.exit(__doc__)
    runner, pck_path, version, out_dir = sys.argv[1:]
    exe = embed(strip_pack(open(runner, 'rb').read()), open(pck_path, 'rb').read())
    stage = os.path.join(out_dir, 'Envoy')
    shutil.rmtree(stage, ignore_errors=True)
    os.makedirs(stage)
    with open(os.path.join(stage, 'Envoy.x86_64'), 'wb') as f:
        f.write(exe)
    os.chmod(os.path.join(stage, 'Envoy.x86_64'), 0o755)
    shutil.copy(os.path.join(HERE, 'release', 'install-envoy.sh'), stage)
    shutil.copytree(os.path.join(HERE, 'release', 'steam-art'), os.path.join(stage, 'steam-art'))
    readme = open(os.path.join(HERE, 'release', 'README.txt')).read().replace('{VERSION}', version)
    open(os.path.join(stage, 'README.txt'), 'w').write(readme)
    zpath = os.path.join(out_dir, 'Envoy-%s-Linux.zip' % version)
    with zipfile.ZipFile(zpath, 'w', zipfile.ZIP_DEFLATED) as z:
        for root, _, files in os.walk(stage):
            for fn in sorted(files):
                full = os.path.join(root, fn)
                info = zipfile.ZipInfo.from_file(full, os.path.relpath(full, out_dir))
                info.compress_type = zipfile.ZIP_DEFLATED
                with open(full, 'rb') as src:
                    z.writestr(info, src.read())
    print(zpath)
    for n in zipfile.ZipFile(zpath).namelist():
        print('  ' + n)


if __name__ == '__main__':
    main()
