import struct, sys, zstandard, math
NAMES = ["", "@", "ID", "LIT", "<", "<=", ">", ">=", "==", "!=", "and", "or", "not", "&&", "||", "!", "&", "|", "~", "^", "<<", ">>",
 "+", "-", "*", "**", "/", "%", "=", "+=", "-=", "*=", "**=", "/=", "%=", "<<=", ">>=", "&=", "|=", "^=",
 "if", "elif", "else", "for", "while", "break", "continue", "pass", "return", "match", "when",
 "as", "assert", "await", "breakpoint", "class", "class_name", "const", "enum", "extends", "func", "in", "is", "namespace", "preload", "self", "signal", "static", "super", "trait", "var", "void", "yield",
 "[", "]", "{", "}", "(", ")", ",", ";", ".", "..", ":", "$", "->", "_", "NL", "IND", "DED", "PI", "TAU", "INF", "NAN", "VCS", "`", "?", "ERR", "EOF"]
def u32(b, o): return struct.unpack_from('<I', b, o)[0]
def dec_variant(b, o):
    h = u32(b, o); t = h & 0xffff; f64 = h & (1 << 16); o += 4
    if t == 0: return None, o
    if t == 1: return bool(u32(b, o)), o + 4
    if t == 2:
        if f64: return struct.unpack_from('<q', b, o)[0], o + 8
        return struct.unpack_from('<i', b, o)[0], o + 4
    if t == 3:
        if f64: return struct.unpack_from('<d', b, o)[0], o + 8
        return struct.unpack_from('<f', b, o)[0], o + 4
    if t in (4, 21, 22):
        n = u32(b, o); o += 4
        s = b[o:o + n].decode('utf-8'); o += n
        o += (4 - n % 4) % 4
        return (('S', s) if t == 4 else ('N', s) if t == 21 else ('P', s)), o
    raise ValueError('variant type %d' % t)
def lit(v):
    if v is None: return 'null'
    if v is True: return 'true'
    if v is False: return 'false'
    if isinstance(v, int): return str(v)
    if isinstance(v, float):
        if math.isinf(v): return 'INF' if v > 0 else '-INF'
        r = repr(v)
        if 'e' in r and '.' not in r.split('e')[0]: r = r.replace('e', '.0e')
        return r
    k, s = v
    e = s.replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n').replace('\t', '\\t').replace('\r', '\\r')
    return {'S': '', 'N': '&', 'P': '^'}[k] + '"' + e + '"'
def decode(path):
    d = open(path, 'rb').read()
    size = u32(d, 8)
    b = zstandard.ZstdDecompressor().decompress(d[12:], max_output_size=size) if size else d[12:]
    nid, ncon, nlines, ntok = u32(b, 0), u32(b, 4), u32(b, 8), u32(b, 16)
    o = 20; ids = []
    for _ in range(nid):
        n = u32(b, o); o += 4
        ids.append(''.join(chr(struct.unpack('<I', bytes(x ^ 0xb6 for x in b[o + 4 * j:o + 4 * j + 4]))[0]) for j in range(n))); o += 4 * n
    cons = []
    for _ in range(ncon):
        v, o = dec_variant(b, o); cons.append(v)
    lines = {}; cols = {}
    for _ in range(nlines):
        lines[u32(b, o)] = u32(b, o + 4); o += 8
    for _ in range(nlines):
        cols[u32(b, o)] = u32(b, o + 4); o += 8
    toks = []
    for _ in range(ntok):
        tt = u32(b, o)
        if tt & 0x80: ln = u32(b, o + 4); o += 8
        else: tt = b[o]; ln = u32(b, o + 1); o += 5
        typ = tt & 0x7f; idx = (tt & ~0x80) >> 8
        toks.append((typ, idx, ln))
    assert o == len(b), (o, len(b))
    # rebuild text line by line
    out = []; cur = None; line_no = 1; col = 1
    def text(t):
        typ, idx, _ = t
        n = NAMES[typ]
        if n in ('ID',): return ids[idx]
        if n == '@': return '@' + ids[idx].lstrip('@')
        if n in ('LIT', 'ERR'): return lit(cons[idx])
        if n == 'NAN': return 'NAN'
        return n
    rows = []
    for i, t in enumerate(toks):
        if i == 0 or i in lines:
            rows.append([lines.get(i, t[2]), cols.get(i, 1), []])
        rows[-1][2].append(t)
    res = []
    NOSP_BEFORE = {')', ']', '}', ',', '.', ':', '(', '['}
    for (ln, c, ts) in rows:
        while len(res) < ln - 1: res.append('')
        ind = '\t' * ((c - 1) // 4) + ' ' * ((c - 1) % 4)
        s = ''; prev = None
        for k, t in enumerate(ts):
            w = text(t); n = NAMES[t[0]]
            if prev is not None and n == '=' and NAMES[prev[0]] == ':':
                s = s[:-1] + ' :='
                prev = t
                continue
            if prev is None: s = w
            else:
                pn = NAMES[prev[0]]
                tight = False
                if n in (')', ']', '}', ',', '.', ':') : tight = True
                if n in ('(', '[') and pn in ('ID', ')', ']', 'LIT', 'self', 'super', 'preload', 'assert', 'await_x'): tight = True
                if pn in ('(', '[', '{', '.', '$', '@', '&', '^'): tight = pn in ('(', '[', '.', '$', '@')
                if pn == '{': tight = False
                if n == '}': tight = False
                # unary minus / not
                if pn in ('-', '+') and k >= 2 and NAMES[ts[k - 2][0]] in ('(', '[', ',', '=', '==', '!=', '<', '>', '<=', '>=', 'return', ':', '+', '-', '*', '/', 'and', 'or', 'not', 'if', 'elif', 'while', 'in', '+=', '-=', '*=', '/=', '{', 'when'): tight = True
                if pn in ('-', '+') and k == 1: tight = True
                if pn == '!': tight = True
                if pn == '~': tight = True
                s += w if tight else ' ' + w
            prev = t
        if len(res) >= ln:  # several rows on one line (should not happen) - append
            res[ln - 1] += ' ' + s
        else:
            res.append(ind + s)
    return '\n'.join(res) + '\n'
if __name__ == '__main__':
    sys.stdout.write(decode(sys.argv[1]))
