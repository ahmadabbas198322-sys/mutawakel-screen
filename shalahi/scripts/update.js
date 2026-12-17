// Runs in GitHub Actions every hour: reads the YouTube channel and rebuilds data/content.json
const fs = require('fs');
const path = require('path');
const core = require('./youtube-core.js');

const ROOT = path.join(__dirname, '..');
const OUT = path.join(ROOT, 'data', 'content.json');
const CACHE = path.join(ROOT, 'data', 'cache.json');
const HANDLE = process.env.YT_HANDLE || '@alshalahi_masjd';

(async () => {
  const old = fs.existsSync(OUT) ? JSON.parse(fs.readFileSync(OUT, 'utf8')) : { items: [] };
  const cache = fs.existsSync(CACHE) ? JSON.parse(fs.readFileSync(CACHE, 'utf8')) : {};
  // seed the cache from the existing file so old videos are not re-fetched one by one
  for (const it of old.items || []) if (!cache[it.id] && it.src === 'youtube') cache[it.id] = { v: 2, description: '', seconds: it.seconds, published: it.published };

  const fetchFn = (url, opts) => fetch(url, opts);
  const fresh = await core.scrapeChannel(fetchFn, HANDLE, cache, (m) => console.log(m));

  // safety: if YouTube blocked us or returned a partial page, keep the old file
  if (fresh.items.length < Math.floor((old.items || []).length * 0.8)) {
    console.error(`Only ${fresh.items.length} items (was ${old.items.length}). Keeping the previous data.`);
    process.exit(0);
  }
  // keep only the small parts of descriptions we need (hashtags)
  for (const id in cache) if (cache[id].description) cache[id].description = (cache[id].description.match(/#[\p{L}\p{N}_]+/gu) || []).join(' ');

  const strip = (d) => JSON.stringify({ ...d, updated: undefined });
  if (strip(fresh) === strip(old)) { console.log('No changes.'); }
  else { fs.writeFileSync(OUT, JSON.stringify(fresh, null, 1)); console.log(`Wrote ${fresh.items.length} items.`); }
  fs.writeFileSync(CACHE, JSON.stringify(cache));
})().catch((e) => { console.error(e); process.exit(1); });
