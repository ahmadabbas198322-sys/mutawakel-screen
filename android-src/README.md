مشروع apktool لتطبيق الشاشة (tv.apk) — النسخة 7.4 (versionCode 46). النسخة التجريبية tv-trial.apk تنبني من نفس المشروع: TRIAL_DAYS=30 في index.html، وMainActivity بدون Upd.startUrl، وversionCode أقل من العادية (45) حتى تنثبت العادية فوقها للتفعيل.
ملفات الصفحة (assets) ما تنحفظ هنا: هي نفس ملفات المستودع المذكورة في web.json.
البناء: انسخ ملفات web.json إلى android-src/assets ثم: java -jar apktool.jar b android-src -o tv-unsigned.apk
ثم وقّعه بمفتاح التطبيق: python3 tools/build_apk.py tv-unsigned.apk . tv.apk KEY.p12 PASSFILE
قبل أي رفع يغيّر الشاشة: python3 tools/web_manifest.py (يحدّث رقم النسخة وweb.json لزر «تحديث من الإنترنت»).
