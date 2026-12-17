(function () {
  const S = window.SITE, A = window.App, esc = A.esc;
  const app = document.getElementById('app');
  const BABS = ['الطهارة', 'الصلاة', 'الصيام', 'الزكاة', 'الحج والعمرة', 'النكاح', 'الطلاق', 'المعاملات', 'المواريث', 'اللباس والزينة', 'الأطعمة', 'الأيمان والنذور', 'العقيدة', 'الآداب'];
  let data = null, pass = sessionStorage.getItem('adm') || '', view = 'add', editing = null, filter = '';

  const toast = (m) => { const t = document.createElement('div'); t.className = 'toast'; t.textContent = m; document.body.appendChild(t); setTimeout(() => t.remove(), 3500); };
  async function post(body) {
    const r = await fetch(S.api, { method: 'POST', headers: { 'content-type': 'text/plain;charset=utf-8' }, body: JSON.stringify({ ...body, password: pass }) });
    return r.json();
  }

  function setupNote() {
    app.innerHTML = `<div class="layout"><div class="pane"><div class="panel"><h1>تجهيز لوحة التحكم</h1>
      <p style="margin:0">لوحة التحكم تحتاج ربطها بملف Google Sheets مرة واحدة فقط:</p>
      <ol style="margin:0;padding-inline-start:22px;display:flex;flex-direction:column;gap:8px">
        <li>أنشئ ملف Google Sheets جديداً باسم «موقع الجامع».</li>
        <li>من القائمة: <b>الإضافات ← Apps Script</b>، والصق محتوى الملف <code>apps-script/Code.gs</code>.</li>
        <li>شغّل الدالة <b>setup</b> ووافق على الأذونات.</li>
        <li><b>Deploy ← New deployment ← Web app</b>، واختر: Execute as: <b>Me</b> و Who has access: <b>Anyone</b>.</li>
        <li>انسخ رابط Web app وضعه في الملف <code>js/config.js</code> في الحقل <code>api</code>.</li>
      </ol></div></div></div>`;
  }

  function login(err) {
    app.innerHTML = `<div class="layout"><div class="pane" style="max-width:440px;margin-inline:auto"><form class="panel" id="lf">
      <h1>تسجيل الدخول</h1>
      <p class="muted" style="margin:0;font-size:16px">أول دخول: الكلمة التي تكتبها (6 أحرف فأكثر) تصبح كلمة المرور الدائمة.</p><div class="f"><label for="pw">كلمة المرور</label><input id="pw" type="password" autocomplete="current-password" required></div>
      ${err ? `<p style="margin:0;color:#9B2C2C">${esc(err)}</p>` : ''}
      <button class="btn solid">دخول</button></form></div></div>`;
    document.getElementById('lf').addEventListener('submit', async (e) => {
      e.preventDefault();
      pass = document.getElementById('pw').value;
      try { const r = await post({ action: 'check' }); if (r.ok) { sessionStorage.setItem('adm', pass); start(); } else login(r.error || 'تعذّر الدخول'); }
      catch (x) { login('تعذّر الاتصال بالخادم'); }
    });
  }

  function parseLink(u) {
    u = (u || '').trim();
    let m = u.match(/(?:youtu\.be\/|[?&]v=|\/shorts\/|\/live\/|\/embed\/)([\w-]{11})/);
    if (m) return { src: 'youtube', id: m[1], url: 'https://www.youtube.com/watch?v=' + m[1], short: /\/shorts\//.test(u) };
    m = u.match(/instagram\.com\/(?:[\w.]+\/)?(p|reel|reels|tv)\/([\w-]+)/);
    if (m) return { src: 'instagram', id: m[2], url: `https://www.instagram.com/${m[1] === 'p' ? 'p' : 'reel'}/${m[2]}/`, short: true };
    return null;
  }

  function counts() {
    return { pending: data.items.filter((i) => i.needsReview && !i.reviewed && !i.hidden).length };
  }

  function shell(inner) {
    const c = counts();
    const nav = [['add', 'إضافة مقطع'], ['pending', 'بانتظار المراجعة', c.pending], ['all', 'كل المحتوى'], ['help', 'طريقة النشر بالهاشتاق'], ['settings', 'كلمة المرور']];
    app.innerHTML = `<div class="layout"><nav class="side" aria-label="أقسام لوحة التحكم">${nav.map(([k, l, n]) => `<button data-v="${k}" aria-current="${view === k}">${l}${n ? `<span class="badge">${n}</span>` : ''}</button>`).join('')}</nav><div class="pane">${inner}</div></div>`;
    app.querySelectorAll('[data-v]').forEach((b) => b.addEventListener('click', () => { view = b.dataset.v; editing = null; render(); }));
  }

  function form(it) {
    const T = A.TYPES;
    const speakers = [...new Set(data.items.map((i) => i.speaker).filter(Boolean))];
    const topics = [...new Set(data.items.flatMap((i) => i.topics || []))];
    const series = [...new Set(data.items.map((i) => i.series).filter(Boolean))];
    const thumb = it ? A.thumb(it) : '';
    return `<form class="panel" id="ef">
      <h1>${it && !it.isNew ? 'تعديل مقطع' : 'إضافة مقطع'}</h1>
      <div class="f"><label for="url">رابط المقطع من يوتيوب أو إنستجرام</label>
        <div style="display:flex;gap:10px;flex-wrap:wrap"><input id="url" dir="ltr" style="flex:1 1 260px" value="${esc(it ? it.url || (it.src === 'youtube' ? 'https://www.youtube.com/watch?v=' + it.id : '') : '')}" placeholder="https://youtube.com/shorts/…" ${it && !it.isNew ? 'readonly' : ''}>
        ${it && !it.isNew ? '' : '<button type="button" class="btn solid" id="fetch">جلب البيانات</button>'}</div></div>
      <div id="pv">${it ? `<div class="preview"><div class="pimg">${thumb ? `<img src="${esc(thumb)}" alt="">` : ''}</div><div style="flex:1 1 220px"><div class="meta muted" style="font-size:13px">${it.src === 'instagram' ? 'إنستجرام' : 'يوتيوب'}${it.short ? ' · مقطع قصير' : ''}${it.rawTitle ? ' · العنوان الأصلي: ' + esc(it.rawTitle) : ''}</div><div style="font-weight:600;font-size:18px">${esc(it.title || '')}</div></div></div>` : ''}</div>
      ${it ? `
      <div class="f"><span class="lbl">النوع</span><div class="types" role="radiogroup">${A.ORDER.map((t) => `<label><input type="radio" name="type" value="${t}"${it.type === t ? ' checked' : ''}><span>${T[t].one}</span></label>`).join('')}</div></div>
      <div class="cols">
        <div class="f"><label for="title">العنوان في الموقع</label><input id="title" required value="${esc(it.title || '')}"></div>
        <div class="f"><label for="speaker">الشيخ / القارئ</label><input id="speaker" list="spk" value="${esc(it.speaker || '')}"><datalist id="spk">${speakers.map((s) => `<option value="${esc(s)}">`).join('')}</datalist></div>
        <div class="f" id="babf"><label for="bab">باب الفقه (للفتاوى)</label><input id="bab" list="babs" value="${esc(it.bab || '')}"><datalist id="babs">${BABS.map((s) => `<option value="${esc(s)}">`).join('')}</datalist></div>
        <div class="f"><label for="series">السلسلة (اختياري)</label><input id="series" list="ser" value="${esc(it.series || '')}"><datalist id="ser">${series.map((s) => `<option value="${esc(s)}">`).join('')}</datalist></div>
      </div>
      <div class="f"><label for="topics">المواضيع (افصل بينها بفاصلة)</label><input id="topics" list="tps" value="${esc((it.topics || []).join('، '))}"><datalist id="tps">${topics.map((s) => `<option value="${esc(s)}">`).join('')}</datalist></div>
      <div class="f"><label for="summary">الملخص (اختياري)</label><textarea id="summary" placeholder="سطر أو سطران يظهران تحت العنوان">${esc(it.summary || '')}</textarea></div>
      <div class="cols">
        <div class="f"><label for="published">تاريخ النشر</label><input id="published" type="date" value="${esc(it.published || '')}"></div>
        ${it.src === 'instagram' ? `<div class="f"><label for="thumb">رابط صورة (اختياري)</label><input id="thumb" dir="ltr" value="${esc(it.thumb || '')}"></div>` : ''}
      </div>
      <div class="checks"><label><input type="checkbox" id="featured"${it.featured ? ' checked' : ''}> اجعله في واجهة الصفحة الرئيسية</label><label><input type="checkbox" id="hidden"${it.hidden ? ' checked' : ''}> مخفي عن الزوار</label></div>
      <div class="btnr"><button class="btn gold" id="save">حفظ ونشر</button><button type="button" class="btn" id="cancel">إلغاء</button>
      ${it.reviewed && !it.isNew ? '<button type="button" class="btn" id="reset" style="margin-inline-start:auto">إرجاع للتصنيف التلقائي</button>' : ''}</div>` : ''}
    </form>`;
  }

  function bindForm() {
    const f = document.getElementById('ef');
    const fb = document.getElementById('fetch');
    if (fb) fb.addEventListener('click', async () => {
      const p = parseLink(document.getElementById('url').value);
      if (!p) { toast('الرابط غير معروف. الصق رابط يوتيوب أو إنستجرام.'); return; }
      const ex = data.byId.get(p.id);
      if (ex) { editing = { ...ex }; render(); toast('هذا المقطع موجود في الموقع — عدّل بياناته هنا'); return; }
      let title = '', thumb = '';
      if (p.src === 'youtube') {
        try { const r = await fetch('https://www.youtube.com/oembed?format=json&url=' + encodeURIComponent(p.url)); const j = await r.json(); title = j.title || ''; } catch (e) {}
      }
      editing = { ...p, isNew: true, title, rawTitle: title, thumb, type: p.short ? 'fatwa' : 'khutba', topics: [], published: new Date().toISOString().slice(0, 10) };
      render();
      if (!title) toast('اكتب العنوان يدوياً');
    });
    if (!editing) return;
    const babf = document.getElementById('babf');
    const syncBab = () => { const t = f.querySelector('[name=type]:checked'); babf.style.display = t && t.value === 'fatwa' ? '' : 'none'; };
    f.querySelectorAll('[name=type]').forEach((r) => r.addEventListener('change', syncBab)); syncBab();
    document.getElementById('cancel').addEventListener('click', () => { editing = null; render(); });
    const rs = document.getElementById('reset');
    if (rs) rs.addEventListener('click', async () => {
      if (!confirm('سيرجع المقطع لتصنيفه التلقائي من يوتيوب. متابعة؟')) return;
      const r = await post({ action: 'delete', id: editing.id }); if (r.ok) { toast('تم'); await reload(); editing = null; render(); } else toast(r.error || 'تعذّر الحفظ');
    });
    f.addEventListener('submit', async (e) => {
      e.preventDefault();
      const g = (id) => (document.getElementById(id) || {}).value || '';
      const type = (f.querySelector('[name=type]:checked') || {}).value || editing.type;
      const item = {
        id: editing.id, src: editing.src, url: editing.url || '', type, title: g('title').trim(), speaker: g('speaker').trim(),
        bab: type === 'fatwa' ? g('bab').trim() : '', series: g('series').trim(), topics: g('topics'), summary: g('summary').trim(),
        featured: document.getElementById('featured').checked, hidden: document.getElementById('hidden').checked,
        thumb: g('thumb').trim(), published: g('published'), seconds: editing.seconds || '', short: editing.short ? 'true' : '',
      };
      const btn = document.getElementById('save'); btn.disabled = true; btn.textContent = 'جارٍ الحفظ…';
      try { const r = await post({ action: 'save', item }); if (r.ok) { toast('تم الحفظ — يظهر في الموقع خلال دقيقة'); await reload(); editing = null; view = view === 'add' ? 'all' : view; render(); } else { toast(r.error || 'تعذّر الحفظ'); btn.disabled = false; btn.textContent = 'حفظ ونشر'; } }
      catch (x) { toast('تعذّر الاتصال'); btn.disabled = false; btn.textContent = 'حفظ ونشر'; }
    });
  }

  const listRow = (i) => `<div class="item"><span style="display:flex;flex-direction:column;min-width:0"><span style="font-weight:600">${esc(i.title)}</span><span class="meta">${esc(A.TYPES[i.type]?.one || '')}${i.bab ? ' · ' + esc(i.bab) : ''}${i.speaker ? ' · ' + esc(i.speaker) : ''} · ${i.src === 'instagram' ? 'إنستجرام' : 'يوتيوب'}${i.short ? ' قصير' : ''}${i.hidden ? ' · <b>مخفي</b>' : ''}${i.featured ? ' · <b>في الواجهة</b>' : ''}${i.reviewed ? ' · معدّل يدوياً' : ''}</span></span>
    <span class="acts">${i.needsReview && !i.reviewed ? `<button class="p" data-ok="${esc(i.id)}">اعتماد</button>` : ''}<button${i.needsReview && !i.reviewed ? '' : ' class="p"'} data-edit="${esc(i.id)}">تعديل</button>${!i.hidden && i.needsReview && !i.reviewed ? `<button data-hide="${esc(i.id)}">إخفاء</button>` : ''}</span></div>`;

  function bindRows() {
    app.querySelectorAll('[data-edit]').forEach((b) => b.addEventListener('click', () => { editing = { ...data.byId.get(b.dataset.edit) }; render(); window.scrollTo(0, 0); }));
    const quick = (attr, patch, msg) => app.querySelectorAll('[' + attr + ']').forEach((b) => b.addEventListener('click', async () => {
      const it = data.byId.get(b.getAttribute(attr));
      b.disabled = true;
      const item = { id: it.id, src: it.src, url: it.url || '', type: it.type, title: it.title, speaker: it.speaker, bab: it.bab, series: it.series, topics: (it.topics || []).join('، '), summary: it.summary || '', published: it.published, seconds: it.seconds, short: it.short ? 'true' : '', featured: false, hidden: false, ...patch };
      const r = await post({ action: 'save', item });
      if (r.ok) { toast(msg); await reload(); render(); } else { toast(r.error || 'تعذّر'); b.disabled = false; }
    }));
    quick('data-hide', { hidden: true }, 'أُخفي');
    quick('data-ok', {}, 'اعتُمد');
  }

  function render() {
    if (editing) { shell(form(editing)); bindForm(); return; }
    if (view === 'add') { shell(form(null)); bindForm(); return; }
    if (view === 'pending') {
      const p = data.items.filter((i) => i.needsReview && !i.reviewed && !i.hidden);
      shell(`<div class="panel"><h1>بانتظار المراجعة</h1><p class="muted" style="margin:0">مقاطع نزلت تلقائياً بلا هاشتاق تصنيف ولا قائمة تشغيل، فخمّن الموقع نوعها. راجعها ثم احفظها أو أخفِها.</p>${p.map(listRow).join('') || '<p class="empty">لا يوجد شيء للمراجعة.</p>'}</div>`);
      bindRows(); return;
    }
    if (view === 'all') {
      const words = filter.split(/\s+/).filter(Boolean);
      const r = data.items.filter((i) => words.every((w) => (i.title + ' ' + i.speaker + ' ' + (i.rawTitle || '') + ' ' + (A.TYPES[i.type]?.one || '')).includes(w)));
      shell(`<div class="panel"><h1>كل المحتوى <span class="muted" style="font-size:16px">(${data.items.length})</span></h1><div class="f"><label for="flt" class="sr">بحث</label><input id="flt" type="search" placeholder="ابحث بالعنوان أو الشيخ أو النوع" value="${esc(filter)}"></div><div id="rows">${r.slice(0, 80).map(listRow).join('')}</div>${r.length > 80 ? '<p class="muted">اكتب في البحث لتضييق النتائج.</p>' : ''}</div>`);
      const flt = document.getElementById('flt');
      flt.addEventListener('change', () => { filter = flt.value.trim(); render(); });
      bindRows(); return;
    }
    if (view === 'help') {
      shell(`<div class="panel"><h1>النشر بالهاشتاق</h1><p style="margin:0">اكتب هاشتاق النوع في وصف المقطع على يوتيوب، فيصنّفه الموقع تلقائياً خلال ساعة:</p>
      <div class="chips">${['#خطبة', '#فتوى', '#درس', '#مجلس_فقهي', '#ملتقى', '#مقطع_دعوي', '#تلاوة'].map((h) => `<span class="chip">${h}</span>`).join('')}</div>
      <p style="margin:0">وللفتاوى اكتب الباب أيضاً:</p>
      <div class="chips">${BABS.map((b) => `<span class="chip">#باب_${b.replace(/ /g, '_')}</span>`).join('')}</div>
      <p style="margin:0">ولإضافة موضوع للفهرس: <span class="chip">#موضوع_بر_الوالدين</span></p>
      <div class="note">مثال وصف فتوى: <b>#فتوى #باب_الصيام</b>. المقاطع بلا هاشتاق يخمّن الموقع نوعها من العنوان وقائمة التشغيل، وتظهر لك في «بانتظار المراجعة» إن لم يكن لها قائمة تشغيل.<br>مقاطع إنستجرام تُضاف من «إضافة مقطع» بلصق رابطها.</div></div>`);
      return;
    }
    if (view === 'settings') {
      shell(`<form class="panel" id="pf"><h1>تغيير كلمة المرور</h1><div class="f"><label for="np">كلمة المرور الجديدة (6 أحرف على الأقل)</label><input id="np" type="password" minlength="6" required autocomplete="new-password"></div><div class="btnr"><button class="btn solid">حفظ</button></div></form>`);
      document.getElementById('pf').addEventListener('submit', async (e) => {
        e.preventDefault(); const np = document.getElementById('np').value;
        const r = await post({ action: 'password', newPassword: np });
        if (r.ok) { pass = np; sessionStorage.setItem('adm', np); toast('تم تغيير كلمة المرور'); } else toast(r.error || 'تعذّر');
      });
    }
  }

  async function reload() { data = await A.load({ keepHidden: true }); }

  async function start() {
    document.getElementById('logout').hidden = false;
    document.getElementById('logout').onclick = () => { sessionStorage.removeItem('adm'); pass = ''; location.reload(); };
    await reload();
    render();
  }

  if (!S.api) { setupNote(); return; }
  if (!pass) login(); else start();
})();
