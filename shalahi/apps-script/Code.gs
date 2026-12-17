/**
 * لوحة تحكم موقع جامع سعد الشلاحي — Google Apps Script
 * يحفظ الإضافات والتعديلات اليدوية في ورقة "items" داخل ملف Google Sheets هذا.
 *
 * التركيب (مرة واحدة):
 * 1) من ملف Google Sheets: الإضافات > Apps Script، والصق هذا الملف كاملاً مكان المحتوى.
 * 2) شغّل الدالة setup مرة واحدة (زر ▶ Run) ووافق على الأذونات.
 * 3) Deploy > New deployment > النوع Web app:
 *      Execute as: Me    —    Who has access: Anyone
 *    انسخ رابط Web app وضعه في js/config.js في الحقل api.
 * 4) ادخل لوحة التحكم فوراً: أول كلمة مرور تُكتب هناك (6 أحرف فأكثر) تصبح كلمة المرور الدائمة.
 */

const SHEET = 'items';
const COLS = ['id', 'src', 'url', 'type', 'title', 'speaker', 'bab', 'series', 'topics', 'summary', 'featured', 'hidden', 'thumb', 'published', 'seconds', 'short', 'updated'];

function setup() {
  const ss = SpreadsheetApp.getActiveSpreadsheet();
  let sh = ss.getSheetByName(SHEET);
  if (!sh) sh = ss.insertSheet(SHEET);
  sh.getRange(1, 1, 1, COLS.length).setValues([COLS]).setFontWeight('bold');
  sh.setFrozenRows(1);
  sh.setRightToLeft(true);
}

function sheet_() {
  const sh = SpreadsheetApp.getActiveSpreadsheet().getSheetByName(SHEET);
  if (!sh) throw new Error('شغّل الدالة setup أولاً');
  return sh;
}

function rows_() {
  const sh = sheet_();
  const v = sh.getDataRange().getValues();
  const head = v.shift() || COLS;
  return v.filter((r) => r[0]).map((r) => {
    const o = {};
    head.forEach((h, i) => { o[h] = r[i] instanceof Date ? Utilities.formatDate(r[i], 'Asia/Kuwait', 'yyyy-MM-dd') : r[i]; });
    return o;
  });
}

function json_(o) {
  return ContentService.createTextOutput(JSON.stringify(o)).setMimeType(ContentService.MimeType.JSON);
}

function doGet(e) {
  const cache = CacheService.getScriptCache();
  let out = cache.get('list');
  if (!out) { out = JSON.stringify({ items: rows_() }); try { cache.put('list', out, 60); } catch (err) {} }
  return ContentService.createTextOutput(out).setMimeType(ContentService.MimeType.JSON);
}

function doPost(e) {
  let body = {};
  try { body = JSON.parse(e.postData.contents); } catch (err) { return json_({ ok: false, error: 'bad request' }); }
  const props = PropertiesService.getScriptProperties();
  let pass = props.getProperty('ADMIN_PASSWORD');
  if (!pass && body.action === 'check' && String(body.password || '').length >= 6) {
    // first login sets the permanent password
    props.setProperty('ADMIN_PASSWORD', String(body.password));
    pass = String(body.password);
  }
  if (!pass || body.password !== pass) { Utilities.sleep(800); return json_({ ok: false, error: 'كلمة المرور غير صحيحة' }); }

  const lock = LockService.getScriptLock();
  lock.waitLock(10000);
  try {
    const sh = sheet_();
    const ids = sh.getRange(1, 1, Math.max(sh.getLastRow(), 1), 1).getValues().map((r) => String(r[0]));
    if (body.action === 'check') return json_({ ok: true });

    if (body.action === 'save') {
      const it = body.item || {};
      if (!it.id) return json_({ ok: false, error: 'لا يوجد معرّف للمقطع' });
      if (String(it.featured) === 'true') {
        // one featured item at a time
        const fcol = COLS.indexOf('featured') + 1;
        for (let r = 2; r <= sh.getLastRow(); r++) sh.getRange(r, fcol).setValue('');
      }
      it.updated = new Date().toISOString();
      const row = COLS.map((c) => (it[c] === undefined || it[c] === null ? '' : Array.isArray(it[c]) ? it[c].join('، ') : String(it[c])));
      const at = ids.indexOf(String(it.id));
      if (at > 0) sh.getRange(at + 1, 1, 1, COLS.length).setValues([row]);
      else sh.appendRow(row);
      CacheService.getScriptCache().remove('list');
      return json_({ ok: true });
    }

    if (body.action === 'delete') {
      const at = ids.indexOf(String(body.id));
      if (at > 0) sh.deleteRow(at + 1);
      CacheService.getScriptCache().remove('list');
      return json_({ ok: true });
    }

    if (body.action === 'password' && body.newPassword && String(body.newPassword).length >= 6) {
      PropertiesService.getScriptProperties().setProperty('ADMIN_PASSWORD', String(body.newPassword));
      return json_({ ok: true });
    }
    return json_({ ok: false, error: 'unknown action' });
  } finally {
    lock.releaseLock();
  }
}
