"""Stamp index.html with its version + the sha1 of every other screen file, and write web.json
(the list the in-app «تحديث من الإنترنت» button downloads). Run before every push that changes the screen:
    python3 tools/web_manifest.py           (mosque screen)
    python3 tools/web_manifest.py --diwan   (diwaniya screen)
The same file set goes into tv.apk's assets."""
import hashlib, json, os, re, sys, datetime
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# usage: web_manifest.py [--diwan] [version]   (--diwan stamps diwan/index.html and writes diwan/web.json)
DIWAN = '--diwan' in sys.argv
if DIWAN: sys.argv.remove('--diwan')
R = os.path.join(REPO, 'diwan') if DIWAN else REPO
TOP = ['adhan.mp3', 'adhkar.jpg', 'adhkar-l.jpg', 'brand.png', 'parch.jpg', 'hls.min.js', 'hls.LICENSE'] if DIWAN else ['adhan.mp3', 'takbir.mp3', 'adhkar.jpg', 'brand.png', 'parch.jpg']
DIRS = ['bg', 'days', 'fonts', 'gmonths', 'months', 'thumbs']
def files():
    out = [f for f in TOP if os.path.isfile(os.path.join(R, f))]
    for d in DIRS:
        for root, _, fs in os.walk(os.path.join(R, d)):
            for f in fs:
                out.append(os.path.relpath(os.path.join(root, f), R).replace(os.sep, '/'))
    return sorted(out)
def sha(p): return hashlib.sha1(open(os.path.join(R, p), 'rb').read()).hexdigest()
fl = files()
self_map = {f: sha(f) for f in fl}
ver = sys.argv[1] if len(sys.argv) > 1 else datetime.datetime.now(datetime.timezone(datetime.timedelta(hours=3))).strftime('%Y-%m-%d %H:%M')
ip = os.path.join(R, 'index.html'); s = open(ip, encoding='utf-8').read()
s, n1 = re.subn(r"/\*WEBV\*/.*?/\*END\*/", "/*WEBV*/" + json.dumps(ver) + "/*END*/", s, count=1)
s, n2 = re.subn(r"/\*WEBSELF\*/.*?/\*END\*/", lambda m: "/*WEBSELF*/" + json.dumps(self_map, separators=(',', ':')) + "/*END*/", s, count=1, flags=re.S)
assert n1 == 1 and n2 == 1, 'markers missing in index.html'
open(ip, 'w', encoding='utf-8').write(s)
allf = ['index.html'] + fl
man = {'v': ver, 'files': [[f, os.path.getsize(os.path.join(R, f)), sha(f)] for f in allf]}
open(os.path.join(R, 'web.json'), 'w').write(json.dumps(man, ensure_ascii=False, separators=(',', ':')))
print('version', ver, '-', len(allf), 'files', round(sum(x[1] for x in man['files']) / 1e6, 1), 'MB')
