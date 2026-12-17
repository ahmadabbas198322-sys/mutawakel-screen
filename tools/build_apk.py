"""Rebuild tv.apk with updated web assets, aligned, and signed with APK Signature Scheme v2.
usage: build_apk.py SRC_APK REPO_DIR OUT_APK P12 PWFILE file1 [file2 ...]   (files relative to repo, go to assets/)"""
import sys, struct, zlib, hashlib, zipfile, time
from cryptography.hazmat.primitives.serialization import pkcs12, Encoding, PublicFormat
from cryptography.hazmat.primitives.asymmetric import padding
from cryptography.hazmat.primitives import hashes

src, repo, out, p12, pwf = sys.argv[1:6]
files = sys.argv[6:]
raw = open(src, 'rb').read()
zin = zipfile.ZipFile(src)

def raw_entry(info):
    o = info.header_offset
    assert raw[o:o+4] == b'PK\x03\x04'
    nl, el = struct.unpack('<HH', raw[o+26:o+30])
    s = o + 30 + nl + el
    return raw[s:s+info.compress_size]

STORE_EXT = ('.png', '.jpg', '.jpeg', '.webp', '.mp3', '.ogg', '.woff2', '.woff', '.gif', '.mp4')
entries = []  # (name, method, crc, csize, usize, data, dostime, dosdate)
replace = {('assets/' + f): f for f in files}
seen = set()
for info in zin.infolist():
    n = info.filename
    if n in replace:
        continue
    dt = info.date_time
    if n == 'resources.arsc' and info.compress_type != 0:   # Android 11+ needs it stored (uncompressed, aligned)
        data = zin.read(info); entries.append([n, 0, info.CRC, len(data), len(data), data, dt]); seen.add(n); continue
    entries.append([n, info.compress_type, info.CRC, info.compress_size, info.file_size, raw_entry(info), dt])
    seen.add(n)
now = time.localtime()[:6]
for n, f in replace.items():
    data = open(repo + '/' + f, 'rb').read()
    crc = zlib.crc32(data) & 0xffffffff
    if f.lower().endswith(STORE_EXT):
        method, comp = 0, data
    else:
        c = zlib.compressobj(9, zlib.DEFLATED, -15); comp = c.compress(data) + c.flush(); method = 8
    entries.append([n, method, crc, len(comp), len(data), comp, now])

def dos(dt):
    y, mo, d, h, mi, s = dt
    return ((h << 11) | (mi << 5) | (s // 2)), (((max(1980, y) - 1980) << 9) | (mo << 5) | d)

body = bytearray(); cdir = bytearray()
for n, method, crc, cs, us, data, dt in entries:
    nb = n.encode('utf-8'); off = len(body); t, d = dos(dt)
    extra = b''
    if method == 0:
        pad = (-(off + 30 + len(nb))) % 4
        extra = b'\x00' * pad
    body += struct.pack('<IHHHHHIIIHH', 0x04034b50, 20, 0x800, method, t, d, crc, cs, us, len(nb), len(extra)) + nb + extra + data
    cdir += struct.pack('<IHHHHHHIIIHHHHHII', 0x02014b50, 20, 20, 0x800, method, t, d, crc, cs, us, len(nb), 0, 0, 0, 0, 0, off) + nb
cd_off = len(body)
eocd = struct.pack('<IHHHHIIH', 0x06054b50, 0, 0, len(entries), len(entries), len(cdir), cd_off, 0)

# ---- v2 signature
def chunks_digest(parts):
    ds = []
    for p in parts:
        for i in range(0, len(p), 1 << 20):
            c = p[i:i + (1 << 20)]
            ds.append(hashlib.sha256(b'\xa5' + struct.pack('<I', len(c)) + c).digest())
    return hashlib.sha256(b'\x5a' + struct.pack('<I', len(ds)) + b''.join(ds)).digest()

lp = lambda b: struct.pack('<I', len(b)) + b
digest = chunks_digest([bytes(body), bytes(cdir), eocd])
if p12.endswith('.pem'):
    from cryptography import x509
    from cryptography.hazmat.primitives.serialization import load_pem_private_key
    pem = open(p12, 'rb').read(); key = load_pem_private_key(pem, None); cert = x509.load_pem_x509_certificate(pem)
else:
    key, cert, _ = pkcs12.load_key_and_certificates(open(p12, 'rb').read(), open(pwf, 'rb').read())
cert_der = cert.public_bytes(Encoding.DER)
ALG = 0x0103
signed_data = lp(lp(struct.pack('<I', ALG) + lp(digest))) + lp(lp(cert_der)) + lp(b'')
sig = key.sign(signed_data, padding.PKCS1v15(), hashes.SHA256())
signer = lp(signed_data) + lp(lp(struct.pack('<I', ALG) + lp(sig))) + lp(key.public_key().public_bytes(Encoding.DER, PublicFormat.SubjectPublicKeyInfo))
value = lp(lp(signer))
pair = struct.pack('<QI', 4 + len(value), 0x7109871a) + value
bsize = len(pair) + 8 + 16
block = struct.pack('<Q', bsize) + pair + struct.pack('<Q', bsize) + b'APK Sig Block 42'
eocd2 = eocd[:16] + struct.pack('<I', cd_off + len(block)) + eocd[20:]
open(out, 'wb').write(bytes(body) + block + bytes(cdir) + eocd2)
print('wrote', out, len(entries), 'entries; cert sha256', hashlib.sha256(cert_der).hexdigest().upper())
