/* موقع جامع سعد الشلاحي — كل الصفحات تقرأ من data/content.json
   ثم تطبّق الإضافات والتعديلات اليدوية القادمة من لوحة التحكم (Google Sheet). */
(function () {
  const S = window.SITE || {};
  const BASE = window.BASE || '';

  const TYPES = {
    khutba: { one: 'خطبة', many: 'الخطب', dsc: 'خطب الجمعة والمناسبات' },
    dars: { one: 'درس', many: 'الدروس والسلاسل العلمية', dsc: 'شرح المتون والتفسير والمحاضرات' },
    majlis: { one: 'مجلس فقهي', many: 'المجالس الفقهية', dsc: 'مجالس فقهية في رمضان وغيره' },
    multaqa: { one: 'ملتقى', many: 'الملتقيات', dsc: 'ثبات في زمن المتغيرات، التوحيد أولاً، لتطمئن قلوبكم، الملتقى الرمضاني' },
    fatwa: { one: 'فتوى', many: 'الفتاوى', dsc: 'مقاطع قصيرة مرتبة على أبواب الفقه' },
    clip: { one: 'مقطع دعوي', many: 'المقاطع الدعوية', dsc: 'مقاطع قصيرة من يوتيوب وإنستجرام' },
    tilawa: { one: 'تلاوة', many: 'التلاوات القرآنية', dsc: 'سور من صلاة التراويح وغيرها' },
  };
  const ORDER = ['khutba', 'dars', 'majlis', 'multaqa', 'fatwa', 'clip', 'tilawa'];
  const AR_NUM = ['٠١', '٠٢', '٠٣', '٠٤', '٠٥', '٠٦', '٠٧', '٠٨'];

  const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const q = (k) => new URLSearchParams(location.search).get(k) || '';
  const $ = (sel) => document.querySelector(sel);

  function dur(sec) {
    if (!sec) return '';
    if (sec < 60) return sec + ' ث';
    const m = Math.round(sec / 60);
    if (m < 60) return m + ' د';
    const h = Math.floor(sec / 3600), mm = Math.round((sec % 3600) / 60);
    return h + ' س' + (mm ? ' ' + mm + ' د' : '');
  }
  function durLong(sec) {
    if (!sec) return '';
    const m = Math.round(sec / 60);
    if (m < 1) return 'أقل من دقيقة';
    if (m < 60) return m + ' دقيقة';
    const h = Math.floor(m / 60), r = m % 60;
    return (h === 1 ? 'ساعة' : h === 2 ? 'ساعتان' : h + ' ساعات') + (r ? ' و' + r + ' دقيقة' : '');
  }
  function date(d) {
    if (!d) return '';
    try { return new Date(d + 'T12:00:00').toLocaleDateString('ar-KW-u-nu-latn', { day: 'numeric', month: 'long', year: 'numeric' }); } catch (e) { return d; }
  }
  const link = (it) => BASE + 'v.html?id=' + encodeURIComponent(it.id);
  function thumb(it, big) {
    if (it.thumb) return it.thumb;
    if (it.src === 'youtube') return `https://i.ytimg.com/vi/${it.id}/${big ? 'maxresdefault' : 'hqdefault'}.jpg`;
    return '';
  }
  const imgTag = (it, big) => {
    const src = thumb(it, big);
    if (!src) return '';
    const fb = it.src === 'youtube' ? ` onerror="if(!this.dataset.f){this.dataset.f=1;this.src='https://i.ytimg.com/vi/${esc(it.id)}/hqdefault.jpg'}else{this.remove()}"` : '';
    return `<img src="${esc(src)}" alt="" loading="lazy"${fb}>`;
  };
  const isPortrait = (it) => it.short || it.src === 'instagram' || it.type === 'fatwa' || it.type === 'clip';

  // ---------- data ----------
  async function getJSON(url, ms) {
    const ctl = new AbortController();
    const t = setTimeout(() => ctl.abort(), ms || 15000);
    try { const r = await fetch(url, { signal: ctl.signal, cache: 'no-cache' }); return await r.json(); } finally { clearTimeout(t); }
  }
  const truthy = (v) => v === true || /^(true|1|نعم|yes)$/i.test(String(v || '').trim());
  const splitList = (v) => (Array.isArray(v) ? v : String(v || '').split(/[,،\n]/)).map((s) => s.trim()).filter(Boolean);

  function applyOverrides(data, rows) {
    const byId = new Map(data.items.map((i) => [i.id, i]));
    for (const r of rows || []) {
      if (!r || !r.id) continue;
      let it = byId.get(r.id);
      if (!it) {
        it = { id: r.id, src: r.src || 'youtube', title: '', speaker: '', seconds: 0, short: false, published: '', type: 'clip', bab: '', topics: [], series: '', playlists: [], manual: true };
        data.items.push(it); byId.set(it.id, it);
      }
      for (const k of ['src', 'url', 'type', 'title', 'speaker', 'bab', 'series', 'summary', 'thumb', 'published']) if (r[k]) it[k] = String(r[k]);
      if (r.topics) it.topics = splitList(r.topics);
      if (r.seconds) it.seconds = Number(r.seconds) || it.seconds;
      if (r.short !== undefined && r.short !== '') it.short = truthy(r.short);
      it.featured = truthy(r.featured);
      it.hidden = truthy(r.hidden);
      it.reviewed = true;
      it.needsReview = false;
    }
    data.items.sort((a, b) => (b.published || '').localeCompare(a.published || ''));
    return data;
  }

  async function load(opts) {
    const data = await getJSON(BASE + 'data/content.json');
    let rows = [];
    if (S.api) {
      try { const r = await getJSON(S.api + (S.api.includes('?') ? '&' : '?') + 'action=list', 8000); rows = r.items || []; } catch (e) { console.warn('overrides unavailable', e); }
    }
    applyOverrides(data, rows);
    if (!(opts && opts.keepHidden)) data.items = data.items.filter((i) => !i.hidden);
    data.byId = new Map(data.items.map((i) => [i.id, i]));
    data.plById = new Map((data.playlists || []).map((p) => [p.id, p]));
    return data;
  }

  // ---------- shell ----------
  const ICON_SEARCH = '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>';
  const ICON_ARROW = '<svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true"><path d="M19 12H5M11 6l-6 6 6 6"/></svg>';
  const ICON_PLAY = '<svg width="26" height="26" viewBox="0 0 24 24" fill="#0E3B3D" aria-hidden="true"><path d="M8 5v14l11-7z"/></svg>';

  function shell(active) {
    const nav = [['khutba', 'الخطب'], ['dars', 'الدروس'], ['fatwa', 'الفتاوى'], ['majlis', 'المجالس الفقهية'], ['multaqa', 'الملتقيات'], ['clip', 'المقاطع'], ['tilawa', 'التلاوات']];
    const head = document.getElementById('head');
    if (head) head.outerHTML = `
<header class="site-head"><div class="wrap">
  <a class="brand" href="${BASE}index.html"><img src="${BASE}img/logo.png" alt="${esc(S.name)} رحمه الله"><small>${esc(S.area)}</small></a>
  <button class="menu-btn" aria-expanded="false" aria-controls="nav" aria-label="القائمة"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M4 7h16M4 12h16M4 17h16"/></svg></button>
  <nav class="nav" id="nav" aria-label="الأقسام">
    ${nav.map(([t, l]) => `<a href="${BASE}list.html?type=${t}"${active === t ? ' aria-current="page"' : ''}>${l}</a>`).join('')}
    <a href="${BASE}topic.html" class="gold"${active === 'topics' ? ' aria-current="page"' : ''}>الفهرس الموضوعي</a>
    <form class="search" action="${BASE}list.html" role="search"><label class="sr" for="sq">ابحث</label><input id="sq" name="q" placeholder="ابحث في الموقع" value="${esc(q('q'))}"><button aria-label="ابحث">${ICON_SEARCH}</button></form>
  </nav>
</div></header>`;
    const btn = document.querySelector('.menu-btn');
    if (btn) btn.addEventListener('click', () => { const n = document.getElementById('nav'); const o = n.classList.toggle('open'); btn.setAttribute('aria-expanded', o); });
    const foot = document.getElementById('foot');
    if (foot) foot.outerHTML = `
<footer class="site-foot"><div class="wrap">
  <div style="display:flex;flex-direction:column;gap:6px"><img src="${BASE}img/logo.png" alt="${esc(S.name)}"><span class="muted" style="font-size:17px">${esc(S.area)}</span></div>
  <div class="links">
    <a class="btn" href="${esc(S.youtube)}" target="_blank" rel="noopener">يوتيوب</a>
    <a class="btn" href="${esc(S.instagram)}" target="_blank" rel="noopener">إنستجرام</a>
    ${S.maps ? `<a class="btn" href="${esc(S.maps)}" target="_blank" rel="noopener">موقع الجامع</a>` : ''}
    ${S.askUrl ? `<a class="btn gold" href="${esc(S.askUrl)}" target="_blank" rel="noopener">أرسل سؤالك الفقهي</a>` : ''}
  </div>
</div></footer>`;
  }

  // ---------- pieces ----------
  const row = (it) => `<a class="row" href="${link(it)}"><span style="display:flex;flex-direction:column"><span class="t">${esc(it.title)}</span><span class="s">${esc(it.speaker || '')}</span></span><span class="d">${dur(it.seconds)}</span></a>`;
  const card = (it, lab) => `<a class="card${isPortrait(it) ? ' portrait' : ''}" href="${link(it)}">
    <span class="img">${imgTag(it)}${!isPortrait(it) && it.seconds ? `<span class="dur">${dur(it.seconds)}</span>` : ''}</span>
    ${lab ? `<span class="lab">${esc(lab)}</span>` : ''}
    <span class="t">${esc(it.title)}</span>
    ${it.speaker ? `<span class="s">${esc(it.speaker)}</span>` : ''}</a>`;
  const labelFor = (it) => (it.type === 'fatwa' ? (it.bab ? 'باب ' + it.bab : 'فتوى') : it.series || TYPES[it.type]?.one || '');

  function topicCounts(items) {
    const m = new Map();
    for (const it of items) for (const t of it.topics || []) m.set(t, (m.get(t) || 0) + 1);
    return [...m].sort((a, b) => b[1] - a[1]);
  }

  // ---------- pages ----------
  async function home() {
    shell('home');
    const d = await load();
    const items = d.items;
    const of = (t) => items.filter((i) => i.type === t);
    const khutab = of('khutba').filter((i) => !i.short);
    const hero = items.find((i) => i.featured) || khutab[0];
    if (hero) {
      $('#hero').innerHTML = `<div class="wrap">
        <div>
          <span class="label">${hero.featured && hero.type !== 'khutba' ? esc(TYPES[hero.type]?.one || '') : 'أحدث خطبة'}</span>
          <h1>${esc(hero.title)}</h1>
          ${hero.summary ? `<p class="summary">${esc(hero.summary)}</p>` : ''}
          <div class="meta">${hero.speaker ? `<span>الخطيب: ${esc(hero.speaker)}</span>` : ''}${hero.seconds ? `<span>${durLong(hero.seconds)}</span>` : ''}${hero.published ? `<span>${date(hero.published)}</span>` : ''}</div>
          <div class="actions"><a class="btn gold" href="${link(hero)}">شاهد الخطبة</a><a class="btn light" href="${BASE}list.html?type=khutba">كل الخطب</a></div>
        </div>
        <a class="thumb arch" href="${link(hero)}" aria-label="شاهد: ${esc(hero.title)}">${imgTag(hero, true)}<span class="play"><span>${ICON_PLAY}</span></span></a>
      </div>`;
    }
    $('#latest').innerHTML = `<div class="sec-head"><h2>أحدث الخطب</h2><a href="list.html?type=khutba">كل الخطب (${khutab.length})</a></div>` +
      khutab.filter((i) => i !== hero).slice(0, 5).map(row).join('');
    const fat = of('fatwa');
    $('#fatawa').innerHTML = fat.length ? `<div class="sec-head"><h2>من الفتاوى</h2><a href="list.html?type=fatwa">كل الفتاوى (${fat.length})</a></div><div class="grid tall">${fat.slice(0, 4).map((i) => card(i, labelFor(i))).join('')}</div>` : '';
    $('#library').innerHTML = `<div class="sec-head"><h2>المكتبة</h2><span class="muted" style="font-size:16px">كل ما يُنشر في يوتيوب وإنستجرام يُرتَّب هنا تلقائياً</span></div><div class="lib">` +
      ORDER.map((t, i) => { const n = of(t).length; return n ? `<a href="list.html?type=${t}"><span class="n">${AR_NUM[i]}</span><span><span class="t">${TYPES[t].many}</span><span class="c">${n}</span><span class="dsc">${esc(TYPES[t].dsc)}</span></span>${ICON_ARROW}</a>` : ''; }).join('') + '</div>';
    const lessons = items.filter((i) => ['dars', 'multaqa', 'majlis'].includes(i.type) && i.seconds > 120).slice(0, 5);
    const series = (d.playlists || []).filter((p) => ['dars', 'majlis', 'multaqa'].includes(p.type) && p.count > 0);
    $('#lessons').innerHTML = `<div class="wrap two">
      <div><div class="sec-head"><h2>أحدث الدروس والمحاضرات</h2></div>${lessons.map((i) => `<a class="row" href="${link(i)}"><span style="display:flex;flex-direction:column"><span class="t">${esc(i.title)}</span><span class="s">${esc([i.speaker, i.series].filter(Boolean).join(' · '))}</span></span><span class="d">${dur(i.seconds)}</span></a>`).join('')}</div>
      <div><div class="sec-head"><h2>السلاسل العلمية</h2></div>${series.map((p) => `<a class="row" href="list.html?series=${encodeURIComponent(p.id)}"><span class="k" style="font-size:23px;line-height:1.5">${esc(p.title)}</span><span class="d">${p.count} ${p.count === 2 ? 'مقطعان' : p.count <= 10 ? 'مقاطع' : 'مقطعاً'}</span></a>`).join('')}</div>
    </div>`;
    const tc = topicCounts(items).slice(0, 14);
    $('#topics').innerHTML = `<div class="sec-head"><h2>الفهرس الموضوعي</h2><a href="topic.html">كل المواضيع</a></div>
      <p class="muted" style="margin:0 0 22px">اختر موضوعاً فتظهر لك كل الخطب والفتاوى والدروس والمقاطع التي تناولته في صفحة واحدة.</p>
      <div class="chips">${tc.map(([t, n]) => `<a class="chip" href="topic.html?t=${encodeURIComponent(t)}">${esc(t)}<span class="n">${n}</span></a>`).join('')}</div>`;
  }

  async function list() {
    const type = q('type'), series = q('series'), qq = q('q').trim();
    shell(type || 'search');
    const d = await load();
    let items = d.items;
    let title = 'كل المحتوى', crumb = '';
    const pl = series && d.plById.get(series);
    if (pl) { items = items.filter((i) => (i.playlists || []).includes(series)).sort((a, b) => (a.published || '').localeCompare(b.published || '')); title = pl.title; crumb = TYPES[pl.type]?.many || ''; }
    else if (type && TYPES[type]) { items = items.filter((i) => i.type === type); title = TYPES[type].many; }
    if (qq) title = 'نتائج البحث عن «' + qq + '»';
    document.title = title + ' — ' + S.name;
    $('#phead').innerHTML = `<div class="crumbs"><a href="index.html">الرئيسية</a><span>/</span>${crumb ? `<a href="list.html?type=${pl.type}">${esc(crumb)}</a><span>/</span>` : ''}<span>${esc(pl ? pl.title : TYPES[type]?.many || 'بحث')}</span></div><h1>${esc(title)}</h1>${!qq && TYPES[type] ? `<p class="muted" style="margin:0">${esc(TYPES[type].dsc)}</p>` : ''}`;

    const state = { bab: q('bab'), speaker: q('speaker'), sub: '', text: qq, shown: 24 };
    const babs = [...new Set(items.map((i) => i.bab).filter(Boolean))];
    const speakers = [...new Map(items.filter((i) => i.speaker).map((i) => [i.speaker.replace(/^(?:الشيخ|القارئ)\s+/, ''), i.speaker])).values()];
    const subs = !pl && ['dars', 'multaqa', 'majlis'].includes(type) ? (d.playlists || []).filter((p) => items.some((i) => (i.playlists || []).includes(p.id))) : [];

    function render() {
      let r = items;
      if (state.bab) r = r.filter((i) => i.bab === state.bab);
      if (state.speaker) r = r.filter((i) => i.speaker === state.speaker);
      if (state.text) { const words = state.text.split(/\s+/); r = r.filter((i) => words.every((w) => (i.title + ' ' + i.speaker + ' ' + (i.topics || []).join(' ') + ' ' + (i.rawTitle || '') + ' ' + (i.series || '')).includes(w))); }
      const f = $('#filters');
      f.innerHTML = `
        ${babs.length ? `<div class="line" role="group" aria-label="أبواب الفقه"><button class="chip" aria-pressed="${!state.bab}" data-bab="">الكل</button>${babs.map((b) => `<button class="chip" aria-pressed="${state.bab === b}" data-bab="${esc(b)}">${esc(b)}</button>`).join('')}</div>` : ''}
        ${subs.length ? `<div class="line">${subs.map((p) => `<a class="chip" href="list.html?series=${encodeURIComponent(p.id)}">${esc(p.title)}<span class="n">${p.count}</span></a>`).join('')}</div>` : ''}
        <div class="line">
          <label class="sr" for="ft">ابحث داخل القسم</label><input class="input" id="ft" type="search" placeholder="ابحث بالعنوان أو الموضوع" value="${esc(state.text)}" style="flex:1 1 220px">
          ${speakers.length > 1 ? `<label class="sr" for="fs">الشيخ</label><select class="input" id="fs" style="flex:0 1 240px"><option value="">كل المشايخ</option>${speakers.map((s) => `<option${s === state.speaker ? ' selected' : ''}>${esc(s)}</option>`).join('')}</select>` : ''}
          <span class="count">${r.length} مقطع</span>
        </div>`;
      f.querySelectorAll('[data-bab]').forEach((b) => b.addEventListener('click', () => { state.bab = b.dataset.bab; state.shown = 24; render(); }));
      const ft = f.querySelector('#ft');
      ft.addEventListener('change', () => { state.text = ft.value.trim(); state.shown = 24; render(); });
      ft.addEventListener('search', () => { state.text = ft.value.trim(); state.shown = 24; render(); });
      const fs = f.querySelector('#fs');
      if (fs) fs.addEventListener('change', () => { state.speaker = fs.value; state.shown = 24; render(); });
      const tall = r.length && r.every(isPortrait);
      $('#results').innerHTML = r.length ? `<div class="grid${tall ? ' tall' : ''}">${r.slice(0, state.shown).map((i) => card(i, type === 'fatwa' ? labelFor(i) : (pl ? '' : i.series || (type ? '' : TYPES[i.type]?.one)))).join('')}</div>${r.length > state.shown ? '<div class="more"><button class="btn" id="more">عرض المزيد</button></div>' : ''}` : '<p class="empty">لا توجد نتائج.</p>';
      const m = $('#more');
      if (m) m.addEventListener('click', () => { state.shown += 24; render(); });
    }
    render();
  }

  async function item() {
    const id = q('id');
    shell('');
    const d = await load();
    const it = d.byId.get(id);
    if (!it) { $('#main').innerHTML = '<div class="wrap"><p class="empty">لم نجد هذا المقطع. <a class="gold" href="index.html">العودة للرئيسية</a></p></div>'; return; }
    document.title = it.title + ' — ' + S.name;
    const T = TYPES[it.type] || TYPES.clip;
    const pl = (it.playlists || []).map((p) => d.plById.get(p)).find((p) => p && p.type !== 'khutba' && p.type !== 'tilawa');
    const portrait = isPortrait(it);
    let embed = '';
    if (it.src === 'instagram') embed = `<iframe src="https://www.instagram.com/${it.url && /\/reel\//.test(it.url) ? 'reel' : 'p'}/${encodeURIComponent(it.id)}/embed" title="${esc(it.title)}" allowfullscreen loading="lazy"></iframe>`;
    else embed = `<iframe src="https://www.youtube-nocookie.com/embed/${encodeURIComponent(it.id)}?rel=0" title="${esc(it.title)}" allow="accelerometer; autoplay; clipboard-write; encrypted-media; picture-in-picture" allowfullscreen></iframe>`;
    const ext = it.src === 'instagram' ? (it.url || `https://www.instagram.com/p/${it.id}/`) : `https://www.youtube.com/watch?v=${it.id}`;

    // related: same series first, then shared topics, then same speaker
    const score = (o) => (pl && (o.playlists || []).includes(pl.id) ? 0 : 3) + ((o.topics || []).some((t) => (it.topics || []).includes(t)) ? -2 : 0) + (o.speaker && o.speaker === it.speaker ? -1 : 0) + (o.type === it.type ? -0.5 : 0);
    const rel = d.items.filter((o) => o !== it && (!pl || !(o.playlists || []).includes(pl.id))).map((o) => [score(o), o]).filter(([s]) => s < 3).sort((a, b) => a[0] - b[0]).slice(0, 4).map(([, o]) => o);
    const eps = pl ? d.items.filter((o) => (o.playlists || []).includes(pl.id)).sort((a, b) => (a.published || '').localeCompare(b.published || '')) : [];
    const share = 'https://wa.me/?text=' + encodeURIComponent(it.title + ' — ' + S.name + '\n' + location.href);

    $('#main').innerHTML = `
    <div class="wrap page-head">
      <div class="crumbs"><a href="index.html">الرئيسية</a><span>/</span><a href="list.html?type=${it.type}">${T.many}</a>${pl ? `<span>/</span><a href="list.html?series=${encodeURIComponent(pl.id)}">${esc(pl.title)}</a>` : ''}</div>
      <span class="gold" style="font-size:16px;font-weight:600;display:block;margin-top:14px">${esc(T.one)}${it.bab ? ' · باب ' + esc(it.bab) : ''}${it.published ? ' · ' + date(it.published) : ''}</span>
      <h1>${esc(it.title)}</h1>
      <div class="muted" style="display:flex;flex-wrap:wrap;gap:6px 20px;font-size:17px">${it.speaker ? `<span>${it.type === 'khutba' ? 'الخطيب' : it.type === 'tilawa' ? '' : 'الشيخ'}${it.type === 'tilawa' ? '' : ': '}${esc(it.speaker)}</span>` : ''}${it.seconds ? `<span>${durLong(it.seconds)}</span>` : ''}</div>
    </div>
    <div class="wrap" style="padding-top:24px"><div class="player${portrait ? ' portrait' : ''}">${embed}</div></div>
    <div class="wrap item-body">
      <div class="item-main">
        ${it.summary ? `<div><h2>الخلاصة</h2><p class="summary-text" style="margin:0">${esc(it.summary)}</p></div>` : ''}
        ${eps.length > 1 ? `<div><h2>${esc(pl.title)}</h2>${eps.map((o, i) => `<a class="ep" href="${link(o)}"${o === it ? ' aria-current="true"' : ''}><span class="i">${i + 1}</span><span>${esc(o.title)} <span class="muted" style="font-size:16px">· ${dur(o.seconds)}</span></span></a>`).join('')}</div>` : ''}
        ${rel.length ? `<div><h2>في الموضوع نفسه</h2><div class="grid">${rel.map((o) => card(o, TYPES[o.type]?.one)).join('')}</div></div>` : ''}
      </div>
      <aside class="item-side">
        ${(it.topics || []).length ? `<div><h3>مواضيع المقطع</h3><div class="chips">${it.topics.map((t) => `<a class="chip" href="topic.html?t=${encodeURIComponent(t)}">${esc(t)}</a>`).join('')}</div></div>` : ''}
        <div style="display:flex;flex-direction:column;gap:10px">
          <a class="btn solid" href="${share}" target="_blank" rel="noopener">شارك عبر واتساب</a>
          <a class="btn" href="${esc(ext)}" target="_blank" rel="noopener">افتح في ${it.src === 'instagram' ? 'إنستجرام' : 'يوتيوب'}</a>
        </div>
      </aside>
    </div>`;
  }

  async function topic() {
    const t = q('t');
    shell('topics');
    const d = await load();
    if (!t) {
      document.title = 'الفهرس الموضوعي — ' + S.name;
      $('#main').innerHTML = `<div class="wrap page-head"><div class="crumbs"><a href="index.html">الرئيسية</a><span>/</span><span>الفهرس الموضوعي</span></div><h1>الفهرس الموضوعي</h1><p class="muted" style="margin:0 0 24px">اختر موضوعاً فتظهر لك كل المواد التي تناولته.</p><div class="chips">${topicCounts(d.items).map(([x, n]) => `<a class="chip" href="topic.html?t=${encodeURIComponent(x)}">${esc(x)}<span class="n">${n}</span></a>`).join('')}</div></div><div style="height:48px"></div>`;
      return;
    }
    document.title = t + ' — ' + S.name;
    const items = d.items.filter((i) => (i.topics || []).includes(t));
    $('#main').innerHTML = `<div class="wrap page-head"><div class="crumbs"><a href="index.html">الرئيسية</a><span>/</span><a href="topic.html">الفهرس الموضوعي</a></div><h1>${esc(t)}</h1><p class="muted" style="margin:0">${items.length} مادة في هذا الموضوع</p></div>` +
      ORDER.map((ty) => { const g = items.filter((i) => i.type === ty); return g.length ? `<section class="block wrap" style="padding-block:32px"><div class="sec-head"><h2>${TYPES[ty].many}</h2></div><div class="grid${g.every(isPortrait) ? ' tall' : ''}">${g.map((i) => card(i, ty === 'fatwa' ? labelFor(i) : i.series)).join('')}</div></section>` : ''; }).join('');
  }

  window.App = { home, list, item, topic, load, applyOverrides, TYPES, ORDER, esc, dur, date, thumb, shell };
})();
