// Shared YouTube scraping + classification logic.
// Works in Node 18+ (GitHub Actions) and in a browser on youtube.com (for testing).
// No API key is needed: it reads the same public pages a visitor sees.

const YT = 'https://www.youtube.com';

function makeClient(fetchFn) {
  const headers = {
    'accept-language': 'ar,en;q=0.8',
    'user-agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36',
    cookie: 'CONSENT=YES+1; SOCS=CAI',
  };
  let cfg = null;
  let channelId = null;
  async function rssDates() {
    const out = {};
    if (!channelId) return out;
    try {
      const xml = await (await fetchFn(`${YT}/feeds/videos.xml?channel_id=${channelId}`, { headers })).text();
      for (const m of xml.matchAll(/<yt:videoId>([\w-]{11})<\/yt:videoId>[\s\S]*?<published>(\d{4}-\d{2}-\d{2})/g)) out[m[1]] = m[2];
    } catch (e) {}
    return out;
  }
  async function page(path) {
    const r = await fetchFn(YT + path, { headers });
    const html = await r.text();
    const m = html.match(/var ytInitialData = (\{.*?\});<\/script>/s);
    const key = html.match(/"INNERTUBE_API_KEY":"([^"]+)"/);
    const ver = html.match(/"INNERTUBE_CLIENT_VERSION":"([^"]+)"/);
    if (key && ver) cfg = { key: key[1], version: ver[1] };
    const ch = html.match(/"externalId":"(UC[\w-]{22})"/) || html.match(/"channelId":"(UC[\w-]{22})"/);
    if (ch && !channelId) channelId = ch[1];
    const pr = html.match(/var ytInitialPlayerResponse = (\{.*?\});(?:var|<\/script>)/s);
    return {
      data: m ? JSON.parse(m[1]) : null,
      player: pr ? JSON.parse(pr[1]) : null,
    };
  }
  async function browseCont(token) {
    if (!cfg) return null;
    const r = await fetchFn(`${YT}/youtubei/v1/browse?key=${cfg.key}`, {
      method: 'POST',
      headers: { ...headers, 'content-type': 'application/json' },
      body: JSON.stringify({
        context: { client: { clientName: 'WEB', clientVersion: cfg.version, hl: 'ar', gl: 'KW' } },
        continuation: token,
      }),
    });
    return r.json();
  }
  return { page, browseCont, rssDates };
}

function lockups(d) {
  const out = [];
  (function w(o) {
    if (!o || typeof o !== 'object') return;
    if (o.lockupViewModel) {
      const l = o.lockupViewModel;
      if (l.contentType && l.contentType !== 'LOCKUP_CONTENT_TYPE_VIDEO') return;
      const badges = [];
      (function b(x) {
        if (!x || typeof x !== 'object') return;
        if (x.thumbnailBadgeViewModel) badges.push(x.thumbnailBadgeViewModel.text);
        for (const k in x) b(x[k]);
      })(l.contentImage);
      out.push({ id: l.contentId, title: l.metadata?.lockupMetadataViewModel?.title?.content || '', len: badges.find((t) => /^\d+(:\d+)+$/.test(t || '')) || '' });
      return;
    }
    if (o.shortsLockupViewModel) {
      const s = o.shortsLockupViewModel;
      const id = s.onTap?.innertubeCommand?.reelWatchEndpoint?.videoId;
      if (id) out.push({ id, title: s.overlayMetadata?.primaryText?.content || '', len: '', short: true });
      return;
    }
    if (o.playlistVideoRenderer) {
      const v = o.playlistVideoRenderer;
      out.push({ id: v.videoId, title: v.title?.runs?.[0]?.text || '', len: v.lengthText?.simpleText || '' });
      return;
    }
    for (const k in o) w(o[k]);
  })(d);
  return out;
}

function contToken(d) {
  let c = null;
  (function w(o) {
    if (!o || typeof o !== 'object' || c) return;
    if (o.continuationItemRenderer) {
      c = o.continuationItemRenderer.continuationEndpoint?.continuationCommand?.token || null;
      return;
    }
    for (const k in o) w(o[k]);
  })(d);
  return c;
}

function playlistIds(d) {
  const ids = new Map();
  (function w(o) {
    if (!o || typeof o !== 'object') return;
    if (o.lockupViewModel && o.lockupViewModel.contentType === 'LOCKUP_CONTENT_TYPE_PLAYLIST') {
      const l = o.lockupViewModel;
      ids.set(l.contentId, l.metadata?.lockupMetadataViewModel?.title?.content || '');
      return;
    }
    if (o.gridPlaylistRenderer) {
      ids.set(o.gridPlaylistRenderer.playlistId, o.gridPlaylistRenderer.title?.simpleText || o.gridPlaylistRenderer.title?.runs?.[0]?.text || '');
      return;
    }
    for (const k in o) w(o[k]);
  })(d);
  return [...ids].map(([id, title]) => ({ id, title }));
}

async function browseAll(client, path) {
  const { data } = await client.page(path);
  if (!data) return [];
  let all = lockups(data);
  let tok = contToken(data);
  let n = 0;
  while (tok && n < 40) {
    n++;
    const r = await client.browseCont(tok);
    if (!r) break;
    const more = lockups(r);
    all = all.concat(more);
    tok = more.length ? contToken(r) : null;
  }
  const seen = new Map();
  for (const v of all) if (v.id && !seen.has(v.id)) seen.set(v.id, v);
  return [...seen.values()];
}

async function videoDetails(client, id) {
  const { player } = await client.page('/watch?v=' + id);
  const vd = player?.videoDetails || {};
  const mf = player?.microformat?.playerMicroformatRenderer || {};
  return {
    description: vd.shortDescription || '',
    seconds: Number(vd.lengthSeconds || 0),
    published: (mf.publishDate || mf.uploadDate || mf.liveBroadcastDetails?.startTimestamp || '').slice(0, 10),
    live: !!vd.isLiveContent,
  };
}

// ---------- classification ----------

const TYPES = ['khutba', 'fatwa', 'dars', 'majlis', 'multaqa', 'clip', 'tilawa'];
const TAG_TYPE = {
  'خطبة': 'khutba', 'خطب': 'khutba', 'فتوى': 'fatwa', 'فتاوى': 'fatwa', 'درس': 'dars', 'دروس': 'dars',
  'مجلس': 'majlis', 'مجلس_فقهي': 'majlis', 'المجالس_الفقهية': 'majlis', 'ملتقى': 'multaqa', 'تلاوة': 'tilawa',
  'تلاوات': 'tilawa', 'مقطع': 'clip', 'مقطع_دعوي': 'clip',
};

const BABS = [
  ['الطهارة', /طهار|وضوء|الوضوء|غسل|تيمم|نجاس|حيض|نفاس|جنابة/],
  ['الصلاة', /صلاة|الصلاة|صلى|سجود|ركوع|الجمعة|قصر|جمع الصلاتين|الوتر|إمام/],
  ['الصيام', /صيام|صوم|يفطر|تفطر|مفطر|رمضان|سحور|إفطار|اعتكاف/],
  ['الزكاة', /زكاة|الزكاة|صدقة|زكاة الفطر/],
  ['الحج والعمرة', /حج|عمرة|إحرام|طواف|الأضحية|أضحية|ذي الحجة/],
  ['النكاح', /نكاح|زواج|الزواج|خطبة المرأة|مهر|تنكح|زوجة|الزوج/],
  ['الطلاق', /طلاق|الطلاق|خلع|عدة|رجعة/],
  ['المعاملات', /بيع|البيوع|ربا|الربا|قرض|تقسيط|معاملات|أسهم|تجارة/],
  ['المواريث', /ميراث|مواريث|وصية|الوصايا|تركة/],
  ['اللباس والزينة', /زينة|لباس|إبرة|تجميل|نضارة|حجاب|نمص|وشم|شعر/],
  ['الأطعمة', /أطعمة|طعام|ذبيحة|ذبائح|صيد/],
  ['الأيمان والنذور', /يمين|حلف|نذر|كفارة/],
];

const TOPICS = [
  ['الأسرة', /أسرة|الأبناء|أبناؤنا|تربية|البيت|الزوج|زواج|المرأة/],
  ['بر الوالدين', /والدين|الوالدين|بالوالدين|والديه|كبار السن/],
  ['الصلاة', /صلاة|الصلاة|المساجد/],
  ['الصيام ورمضان', /صيام|رمضان|الصيام/],
  ['الزكاة والصدقة', /زكاة|صدقة/],
  ['الحج', /حج|العمرة|ذي الحجة/],
  ['العقيدة والتوحيد', /توحيد|التوحيد|عقيدة|العقيدة|الشفاعة|التبرك|السحر|الكهانة|الغيب|التطير|التشاؤم|الولاء|الرياء|الحلف بغير/],
  ['الأخلاق', /أخلاق|احترام|اللسان|اللعان|يلعن|كف عليك|السلام|المشاعر|التحريش|الحسد/],
  ['الدعاء', /دعاء|الدعاء/],
  ['الثبات والابتلاء', /ثبات|الثبات|الثابتون|ابتلاء|الابتلاء|البلاء|الصبر|الأزمات|الفتن|فتن/],
  ['الرقائق', /الوقت|حاسبوا|التوبة|الموت|القلوب|الجنة|التفكر|نعم|نعمة/],
  ['المعاملات المالية', /المعاملات|الربا|البيوع|الاقتصادي|المال/],
  ['الشباب', /الشباب|الهواتف|الهوية/],
  ['المناسبات والبدع', /الاحتفالات|عيد الحب|حفلات|المولد|بدع|الابتداع/],
];

function hashtags(text) {
  return [...(text || '').matchAll(/#([\p{L}\p{N}_]+)/gu)].map((m) => m[1]);
}

function cleanTitle(t) {
  return (t || '')
    .replace(/#[\p{L}\p{N}_]+/gu, '')
    .replace(/\s*[|\-–]?\s*(?:بـ\s*)?(?:ال)?(?:مسجد|جامع) سعد الشلاحي(?: رحمه الله)?/g, '')
    .replace(/["“”«»]/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

function speakerOf(t) {
  const m = t.match(/((?<![\p{L}])(?:فضيلة\s+)?(?:الشيخ\s+)?(?:الدكتور|د\s*\.|د(?=\s))\s*[^\s|.،,/\-]+(?:\s+[^\s|.،,/()\-]+){0,2})/u) ||
    t.match(/((?:فضيلة\s+)?الشيخ\s+[^\s|.،,/]+(?:\s+[^\s|.،,/()]+){0,2})/) ||
    t.match(/(القارئ\s+(?:الشيخ\s+)?[^\s|.،,/]+(?:\s+[^\s|.،,/()]+){0,1})/);
  if (!m) return '';
  let s = m[1].replace(/^فضيلة\s+/, '').replace(/^الشيخ\s+(?=(?:الدكتور|د))/, '').replace(/^الدكتور\s*/, 'د. ').replace(/^د\s*\.?\s*/, 'د. ').trim();
  s = s.replace(/\s+(?:من|في|لسعد|بـ|صلاة|ليلة|خطبة|الدروس|احفظ|مع)(?=\s|$).*$/, '').replace(/[\s\-–]+$/, '');
  return s;
}

function displayTitle(t) {
  let s = cleanTitle(t);
  s = s.replace(/^خطبة الجمعة\s*(?:بعنوان)?\s*:?\s*/, '').replace(/^خطبة\s*\|\s*/, '');
  // drop speaker / series tails after | or / or . when they contain a speaker marker
  s = s.replace(/^لقاء حواري\s*/, '').replace(/^(?:بعنوان)\s*[|:]?\s*/, '');
  const parts = s.split(/\s*[|/]\s*|\s+-\s+/).map((p) => p.replace(/^بعنوان\s*:?\s*/, '')).filter((p) => p && p !== 'بعنوان');
  const keep = parts.filter((p) => p && !/^(?:فضيلة|الشيخ|د\s*\.|د |الدكتور|القارئ|خطبة (?:الشيخ|د)|خطبة الجمعة$|الدروس الرمضانية|صلاة (?:القيام|التراويح))/.test(p.trim()));
  const ep = keep.slice(1).find((p) => /^المجلس\s/.test(p));
  s = (keep[0] || parts[0] || s).trim();
  if (ep) s = ep + ': ' + s;
  s = s.replace(/\s*لفضيلة.*$/, '').replace(/\s*ألقاها.*$/, '').replace(/\s*الموافق.*$/, '').replace(/\s*للشيخ.*$/, '').replace(/\s+من صلاة التراويح/, '');
  s = s.replace(/^(خطبة \S+)\s+بعنوان\s+/, '$1: ');
  s = s.replace(/\s*[.،,]\s*(?:فضيلة\s+)?الشيخ\s+\S+(?:\s+\S+){0,3}\s*$/, '');
  s = s.replace(/\s*(?:\.|،|,)?\s*(?<![\p{L}])(?:فضيلة\s+)?(?:الشيخ\s+)?(?:الدكتور|د\s*\.\s*|د\s)\s*\S+(?:\s+\S+){0,2}\s*$/u, '').trim();
  s = s.replace(/\s*لفضيلة الشيخ.*$/, '').replace(/\s*ألقاها.*$/, '').replace(/^["“]|["”]$/g, '').replace(/[.،]\s*$/, '').trim();
  s = s.replace(/\s+(?:مع|ل)$/, '').trim();
  return s || cleanTitle(t);
}

function playlistType(title) {
  if (/خطب/.test(title)) return 'khutba';
  if (/تراويح|صلاة القيام|تلاو/.test(title)) return 'tilawa';
  if (/المجالس الفقهية|مجلس/.test(title)) return 'majlis';
  if (/ملتقى|الملتقى/.test(title)) return 'multaqa';
  if (/فتاو|فتوى/.test(title)) return 'fatwa';
  return 'dars';
}

function guessType(v) {
  const t = v.rawTitle;
  if (/خطبة|خطب الجمعة/.test(t)) return 'khutba';
  if (/القارئ|تراويح|صلاة القيام|سورة \S+ كامل|ما تيسر من سورة/.test(t) && !/تفسير/.test(t)) return 'tilawa';
  if (v.short) {
    if (/حكم|يجوز|تفطر|يفطر|هل |\?|؟|أحكام|ما الواجب|كفارة/.test(t) || BABS.some(([, re]) => re.test(t))) return 'fatwa';
    return 'clip';
  }
  if (v.seconds && v.seconds <= 90) return 'clip';
  if (v.seconds && v.seconds <= 16 * 60 && /(?:الدكتور|د\.?)\s*علي الوسمي|المتوكل/.test(t)) return 'khutba';
  if (/شرح|التعليق على|تفسير|كتاب/.test(t)) return 'dars';
  return 'dars';
}

function classify(v) {
  const tags = hashtags(v.rawTitle + ' ' + (v.description || ''));
  let type = null;
  for (const tg of tags) if (TAG_TYPE[tg]) { type = TAG_TYPE[tg]; break; }
  let tagged = !!type;
  if (!type && v.playlists.length) type = v.playlists.map((p) => playlistType(p.title))[0];
  if (!type) type = guessType(v);
  if (v.short && !tagged && type !== 'fatwa' && type !== 'clip') type = guessType({ ...v, playlists: [] });
  let bab = '';
  const babTag = tags.find((tg) => tg.startsWith('باب_'));
  if (babTag) bab = babTag.slice(4).replace(/_/g, ' ');
  if (!bab && type === 'fatwa') {
    const hit = BABS.find(([, re]) => re.test(v.rawTitle));
    if (hit) bab = hit[0];
  }
  const topics = type === 'tilawa' ? [] : TOPICS.filter(([, re]) => re.test(v.rawTitle)).map(([n]) => n);
  for (const tg of tags) if (tg.startsWith('موضوع_')) topics.push(tg.slice(6).replace(/_/g, ' '));
  const series = (v.playlists.find((p) => !/خطب الجمعة|صلاة التراويح/.test(p.title))?.title || '').replace(/\s*للشيخ.*$/, '').replace(/\(\s*/g, '(').replace(/\s*\)/g, ')').trim();
  return { type, bab, topics: [...new Set(topics)], series, tagged, needsReview: !tagged && !v.playlists.length };
}

function toSeconds(len) {
  if (!len) return 0;
  return len.split(':').reduce((a, b) => a * 60 + Number(b), 0);
}

async function scrapeChannel(fetchFn, handle, cache, log = () => {}) {
  const client = makeClient(fetchFn);
  const tabs = {};
  for (const tab of ['videos', 'shorts', 'streams']) {
    tabs[tab] = await browseAll(client, `/${handle}/${tab}`);
    log(`${tab}: ${tabs[tab].length}`);
  }
  const plPage = await client.page(`/${handle}/playlists`);
  const pls = playlistIds(plPage.data);
  const playlists = [];
  for (const p of pls) {
    const vids = await browseAll(client, '/playlist?list=' + p.id);
    playlists.push({ ...p, ids: vids.map((v) => v.id), vids });
    log(`playlist ${p.title}: ${vids.length}`);
  }
  const items = new Map();
  const add = (v, extra = {}) => {
    if (!v.id) return;
    const cur = items.get(v.id) || { id: v.id, rawTitle: v.title, len: v.len, short: false, playlists: [] };
    if (!cur.rawTitle && v.title) cur.rawTitle = v.title;
    if (!cur.len && v.len) cur.len = v.len;
    Object.assign(cur, extra);
    items.set(v.id, cur);
  };
  tabs.videos.forEach((v) => add(v));
  tabs.streams.forEach((v) => add(v));
  tabs.shorts.forEach((v) => add(v, { short: true }));
  for (const p of playlists) for (const v of p.vids) { add(v); items.get(v.id).playlists.push({ id: p.id, title: p.title }); }

  const rss = await client.rssDates();
  log(`rss dates: ${Object.keys(rss).length}`);
  const today = new Date().toISOString().slice(0, 10);
  const out = [];
  for (const v of items.values()) {
    let d = cache[v.id];
    if (!d || d.v !== 2 || (!d.published && !rss[v.id] && !d.tried)) {
      const firstSeen = (d && d.firstSeen) || today;
      try { d = { v: 2, ...(await videoDetails(client, v.id)) }; } catch (e) { d = { v: 0, description: '', seconds: 0, published: '' }; }
      d.firstSeen = firstSeen;
      d.tried = true;
      cache[v.id] = d;
    }
    if (!d.published && rss[v.id]) d.published = rss[v.id];
    v.description = d.description;
    v.seconds = d.seconds || toSeconds(v.len);
    v.published = d.published || d.firstSeen || today;
    const c = classify(v);
    out.push({
      id: v.id,
      src: 'youtube',
      title: displayTitle(v.rawTitle),
      rawTitle: cleanTitle(v.rawTitle),
      speaker: speakerOf(cleanTitle(v.rawTitle)),
      seconds: v.seconds,
      short: v.short,
      published: v.published,
      ...c,
      playlists: v.playlists.map((p) => p.id),
    });
  }
  out.sort((a, b) => (b.published || '').localeCompare(a.published || ''));
  return {
    updated: new Date().toISOString(),
    playlists: playlists.map((p) => ({ id: p.id, title: p.title.replace(/\s*للشيخ.*$/, '').replace(/\(\s*/g, '(').replace(/\s*\)/g, ')').trim(), type: playlistType(p.title), count: p.ids.length })),
    items: out,
  };
}

const api = { scrapeChannel, classify, displayTitle, speakerOf, cleanTitle, TYPES, BABS, TOPICS, lockups, playlistIds };
if (typeof module !== 'undefined') module.exports = api;
if (typeof window !== 'undefined') window.YTCore = api;
