// One-off: turn the snapshot collected from the channel into data/content.json
const fs = require('fs');
const core = require('./youtube-core.js');
const lines = fs.readFileSync(__dirname + '/seed-raw.txt', 'utf8').trim().split('\n');
const pls = [];
const items = [];
for (const l of lines) {
  const f = l.split('~');
  if (l.startsWith('#')) { pls[+f[0].slice(1)] = { id: f[1], title: f[2] }; continue; }
  const [id, s, sec, pub, pl, ...t] = f;
  const raw = t.join('~');
  const v = { id, rawTitle: raw, short: s === '1', seconds: +sec, playlists: pl ? pl.split('.').map((i) => pls[+i]) : [], description: '' };
  const c = core.classify(v);
  const clean = core.cleanTitle(raw);
  items.push({ id, src: 'youtube', title: core.displayTitle(raw), rawTitle: clean, speaker: core.speakerOf(clean), seconds: +sec, short: v.short,
    published: pub ? `${pub.slice(0, 4)}-${pub.slice(4, 6)}-${pub.slice(6, 8)}` : '', ...c, playlists: v.playlists.map((p) => p.id) });
}
items.sort((a, b) => (b.published || '').localeCompare(a.published || ''));
const playlists = pls.map((p) => ({ ...p, title: p.title.replace(/\s*للشيخ.*$/, '').replace(/\(\s*/g, '(').replace(/\s*\)/g, ')').trim(), type: items.length && require('./youtube-core.js') && (/خطب/.test(p.title) ? 'khutba' : /تراويح|القيام/.test(p.title) ? 'tilawa' : /المجالس الفقهية/.test(p.title) ? 'majlis' : /ملتقى|الملتقى/.test(p.title) ? 'multaqa' : 'dars'), count: items.filter((i) => i.playlists.includes(p.id)).length }));
fs.writeFileSync(__dirname + '/../data/content.json', JSON.stringify({ updated: new Date().toISOString(), playlists, items }, null, 1));
const by = {}; items.forEach((i) => (by[i.type] = (by[i.type] || 0) + 1));
console.log(items.length, by);
for (const i of items) console.log([i.type, i.bab, i.title, i.speaker, i.series].join(' | '));
