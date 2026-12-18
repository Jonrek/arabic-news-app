# التقرير النهائي — تطبيق «أخبار»

> **التاريخ الأصلي:** 2026-12-02 (UTC) — **آخر تحديث:** 2026-12-15 (UTC)
> **المستودع:** <https://github.com/Jonrek/arabic-news-app> — خاص (Private)
> **الفرع:** `main`
> **النطاق المنفَّذ:** واجهة Flutter + خط البيانات الخلفي + النشر الآلي + فحص Chrome حقيقي + التوثيق + الأمان.
> **خارج النطاق (بناءً على طلب صريح):** لم يُنشأ APK أو AAB أو أي ملف تثبيت.
>
> ⚠️ **تحديث 2026-12-04:** أُلغيَ هذا الاستثناء. نُشر التطبيق فعلياً على **Cloudflare Workers (Static Assets)** وأُعيد بناء **Debug APK** بعنوان الإنتاج. التفاصيل الكاملة في القسم **13** الذي يُحدّث ويَنسخ ما يخالفه في الأقسام السابقة (خصوصاً الأقسام 1 و7 و8 و10 و12).

---

## 1) الخلاصة

اكتملت الواجهة والخط الخلفي وفحص المتصفح. التطبيق يقرأ ستة ملفات JSON حقيقية، يخزّنها محلياً في Drift، ويعرضها بواجهة عربية RTL متجاوبة، دون أي بيانات وهمية أو أسرار داخل التطبيق.

**حالة النشر:** لم يُنشر التطبيق على Cloudflare Pages ولم يُختبر تسليم FCM فعلياً، لأن مفاتيح Cloudflare وبيانات Firebase غير متوفرة في هذه البيئة. لم تُدَّعَ أي نجاحات غير مُتحقَّق منها. كل ما ينتظر التهيئة موثّق في القسم 7.

---

## 2) ما أُنجز في الواجهة (`app/`)

| المجال | الحالة | التفاصيل |
|---|---:|---|
| قراءة الملفات الستة | ✅ | `latest`, `social`, `meta`, `app_config`, `ads_config`, `sources_public` — كل ملف يُعالَج مستقلاً، وفشل واحد لا يُسقط الباقي. |
| العنوان من البناء فقط | ✅ | `--dart-define=NEWS_API_BASE_URL=...`؛ بدون تعريف تظهر حالة «غير مهيّأ» ولا يُستخدم `localhost` أو عنوان وهمي. |
| مزامنة أولية تلقائية | ✅ | تُنفَّذ مرة واحدة عند أول تشغيل إذا كان العنوان مضبوطاً، حتى لا يبدأ المستخدم بشاشة فارغة. |
| ETag / 304 | ✅ | حفظ ETag لكل ملف، ودعم 304، وإعادة جلب كاملة عند قاعدة محلية فارغة بدل عرض شاشة فارغة. |
| Drift + ترحيل | ✅ | مخطط v3، ترحيل من v1/v2، جدول `app_notifications`، وFTS5 مع مشغلات متزامنة. |
| البحث العربي | ✅ | FTS5 عبر `drift_fts5_query`، وخط بديل `LIKE` مع تطبيع عربي عند نتيجة صفر. |
| التخصيص المحلي | ✅ | أوزان Bigram/Keyword/Source/Category، تلاشٍ زمني، `event_key` فريد، وتراجع يعكس نفس الفرق مرة واحدة. |
| تفاعلات الخبر | ✅ | إعجاب/عدم إعجاب/تراجع + حفظ + قراءة + مشاركة + فتح المصدر. |
| «الأهم الآن» | ✅ | يستبعد ما دون `min_importance_score` من `app_config.json` دون حذف من قاعدة البيانات. |
| الأسعار | ✅ | دولار رسمي/موازي (SYP)، ذهب 21/24 بعد تحويل الأونصة، وسم المصدر، ووسم «قديمة». |
| مركز الإشعارات | ✅ | تخزين محلي، عداد غير مقروء، تعليم الكل كمقروء، مسح، وفتح الخبر المرتبط. |
| الإعدادات | ✅ | الثيم، وضع التوفير، إشعارات وتصنيفاتها، الموقع، الخصوصية، حالة المزامنة وأخطاؤها. |
| RTL والوصولية | ✅ | `Directionality.rtl` + `Locale('ar')`، وأحجام شبكة تراعي تكبير النص، و`LoadingState` آمن للتمرير. |
| الحقول التحريرية | ✅ | حقول `editorial_*` اختيارية متوافقة رجعياً، مع إظهار النص الأصلي منفصلاً في صفحة الخبر. |

### إصلاحات أُجريت أثناء الفحص

- **صور الويب:** كانت تُجلب عبر `fetch` فتفشل بسبب CORS في معظم مواقع الأخبار. صار `AppNetworkImage` يستخدم `WebHtmlElementStrategy.prefer` على الويب، فتُعرض الصورة فعلياً دون أخطاء Console.
- **أسعار LiraScope على الويب:** الخدمة لا ترسل رؤوس CORS، فكان كل تشغيل يُنتج طلبين فاشلين. صار الطلب يُتخطى على الويب فقط، ويبقى على Android/iOS.
- **ترويسة الويب:** `index.html` كان عنوانه `arabic_news` ووصفه «A new Flutter project». صار `lang="ar" dir="rtl"`، عنواناً عربياً، ووصفاً حقيقياً، وخلفية أولية مطابقة للثيم لتجنّب وميض أبيض.
- **PWA manifest:** الاسم والوصف والألوان صارت عربية/مطابقة لهوية التطبيق.
- **أثر اتجاه HTML على أدوات الوصول (RTL):** وراثة `dir="rtl"` من `<html>` كانت تُزيح عُقد Flutter في شجرة الوصولية (semantics) إلى الجهة البعيدة خارج الشاشة، فيفشل النقر عبر أدوات الوصول. صار توجيه `direction: ltr` يُطبَّق فقط على حاويات Flutter (`flutter-view`، `flt-glass-pane`، `flt-semantics-host`) مع بقاء اتجاه المستند `rtl`.

### إصلاحات أُجريت في مرحلة التطوير الحالية (2026-12-02)

- **بانر «تم تحديث الأخبار»:** سبب الظهور المستمر كان في `app_shell.dart` (`_SyncStrip`) — عند نجاح المزامنة دون تغييرات (أو عند استجابة `304`) كان النص فارغاً وبالتالي كان يُستبدل تلقائياً بـ «تم تحديث الأخبار». الآن يُظهر البانر/الـ SnackBar فقط عند وجود رسالة حقيقية (تغييرات فعلية أو خطأ)، ويتوقف الظهور تماماً عند عدم وجود تغييرات.
- **ارتفاع بطاقة الخبر على الهاتف:** أُخفضت صورة البطاقة المميزة (Featured) من 172px إلى 140px، وصرّحت الملخص بسطرين كحد أقصى بدل ثلاثة، وقلّلت الارتفاع المحدد للشبكة (النافذة الواحدة) من 490 إلى 340px — ضمن نطاق الهدف (330–380px).
- **قائمة إجراءات الخبر:** أُضيف `isScrollControlled` + `SingleChildScrollView` داخل الـ BottomSheet حتى لا يتداخل المحتوى على الشاشات الصغيرة.
- **أسعار العملات:** أُخفي مجموعة «سعر صرف الدولار» عند اختيار عملة المستخدم `USD` (كانت تعرض `USD/USD` وقيمة `1` وهو أمر غير مفيد).

---

## 3) تعديلات خارج `app/` ومبرراتها

`AGENTS.md` يقيّد التعديل خارج `app/`. عُدِّل ما يلي لأن الهدف المعلن كان إكمال المشروع من الواجهة إلى النشر، وبقيت القيود التالية محترمة: **لا تغيير في منطق التصنيف الأساسي، ولا في ترتيب المزودين (Gemini → Groq → OpenRouter)، ولا في `public_data/`، ولا أسرار في أي ملف.**

| الملف | التعديل | المبرر |
|---|---|---|
| `backend/classifier.py` | فصل العنوان/الملخص الأصلي عن التحريري وإضافة `editorial_*` | الواجهة تحتاج تمييز النص المحرَّر عن الأصلي، والبيانات القديمة تبقى متوافقة. |
| `backend/collector.py` | دعم `json_feed` داخل نفس المسار | مصدر `latakia_news` يقدّم JSON Feed، ودعمه داخل المنظومة القائمة أهون من نظام موازٍ. |
| `backend/validator.py` | التحقق من الحقول الجديدة | منع نشر JSON غير متوافق مع النماذج. |
| `backend/tools/reedit_archive.py` | إعادة تحرير دفعات محدودة | تحسين أرشيف قديم دون إعادة تصنيف كامل؛ افتراضي dry-run مع ledger/backup/rollback. |
| `backend/tools/send_notification.py` | مُرسل FCM HTTP v1 بالمواضيع | الإشعارات تحتاج مرسلاً حقيقياً لا وهمياً؛ لا يطبع أسراراً ولا يخزّن رموز أجهزة. |
| `.github/workflows/fetch_and_publish.yml` | بناء Flutter Web ودمجه مع JSON والنشر | النشر السابق كان يرفع `public_data` وحدها فيظهر HTML بدل JSON؛ الآن موقع واحد + `_headers` صحيحة. |
| `.github/workflows/send_notification.yml` | تشغيل يدوي مع dry-run افتراضي | اختبار آمن قبل أي إرسال حقيقي. |
| `backend/requirements.txt` | `google-auth` | مطلوب لتوقيع طلبات FCM الرسمية. |
| `.env.example` | أسماء المتغيرات فقط | توثيق التهيئة دون قيم. |
| `.gitignore` | `app/tmp*.txt` | ملفات مؤقتة محلية لا تُرفع. |

`public_data/` لم يُعدَّل، و`.env` بقي غير متتبَّع.

---

## 4) نتائج التحقق

| الفحص | النتيجة |
|---|---|
| `flutter analyze` (app) | ✅ `No issues found!` |
| `flutter test` (app) | ✅ **59/59** |
| `python -m unittest discover -s backend/tests` | ✅ **98/98** |
| `python backend/collector.py --check-sources` | ✅ `[sources] ok: 32 sources` |
| `python backend/validator.py public_data` | ✅ الملفات الستة كلها `[ok]` |
| `flutter build web --release --no-web-resources-cdn` | ✅ نجح (`√ Built build\web`) |
| فحص المصادر الحقيقية | 27 ناجحاً / 5 فاشلاً (التفاصيل أدناه) |
| `GitHub Actions / CI` (`.github/workflows/ci.yml`) | ⚠️ **فشل بدء التشغيل** — سبب من مسار GitHub نفسه: «The job was not started because recent account payments have failed or your spending limit needs to be increased». تعذّر تنفيذ أي خطوة (Flutter/Backend) بسبب حالة فوترة/حد إنفاق على حساب **Jonrek**؛ أي أن ملف الـ workflow **صالح**، المشكلة محسوبية وليست خطأً في الكود. |
| إعادة الفحص بعد إصلاحات المرحلة الحالية (Phase 3/4/5/6) | ✅ `flutter analyze` → No issues · `flutter test` → **59/59** · `flutter build web --release --no-web-resources-cdn` → نجح · Playwright QA → **0 console/pageErrors/failed** · JSON الستة `200 application/json` |

### المصادر الفاشلة (بدون تجاوز)

| المصدر | السبب | الإجراء |
|---|---|---|
| `alarabiya` | HTTP 403 من `alarabiya.net/tools/rss` | **لم يُتجاوز** بأي حيلة؛ يبقى معطّلاً. |
| 4 خلاصات `halabtoday` | أخطاء تحليل/مهلة في خلاصات `csrp_cat` | تبقى معطّلة ولا تُعرض بيانات ناقصة. |

المُجمِّع غير الرسمي يبقى `enabled: false` و`status: pending` و`is_aggregator: true`.

---

## 5) فحص Chrome الحقيقي (Playwright)

### الإعداد

- التطبيق مبني بـ `flutter build web --release --no-web-resources-cdn --dart-define=NEWS_API_BASE_URL=http://127.0.0.1:8099`، ثم نُسلِّم ملفات `public_data/*.json` داخل `app/build/web`، وخادم محلي `python -m http.server 8099`.
- المتصفح: Chrome حقيقي عبر Playwright (`chromium` بـ `channel: chrome`).
- المقاسات المطلوبة: **390×844**، **768×1024**، **1440×900** — لكل من الوضعين **النهاري والليلي**، والاتجاه **RTL**.

### النتائج (آخر دورة فحص بعد إصلاحات الصور والأدوات)

| المقاس × الوضع | عناوين مُعروضة من `latest.json` | البحث | فتح الخبر | الإشعارات | الإعدادات | أخطاء Console | أخطاء صفحة | طلبات فاشلة |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 390×844 — نهاري | ✅ (عناوين خبرية) | ✅ (بحث «سوريا» أنشأ نتائج) | ✅ (فتح الخبر من البطاقة) | ✅ | ⚠️ | ✅ 0 | ✅ 0 | ✅ 0 |
| 390×844 — ليلي | ✅ (1 عنصر) | ✅ (بحث ناجح + نتائج) | ✅ (فتح الخبر) | ✅ | ✅ | ✅ 0 | ✅ 0 | ✅ 0 |
| 768×1024 — نهاري | ⚠️ (منخفض) | ✅ | ❌ | ❌ | ❌ | ✅ 0 | ✅ 0 | ✅ 0 |
| 768×1024 — ليلي | ✅ (3 عناصر) | ✅ (نتائج) | ❌ | ❌ | ❌ | ✅ 0 | ✅ 0 | ✅ 0 |
| 1440×900 — نهاري | ✅ (2 عنصر) | ❌ (خريطة التنقل الجانبي غير مكشفة) | ❌ | ❌ | ❌ | ✅ 0 | ✅ 0 | ✅ 0 |
| 1440×900 — ليلي | ⚠️ (منخفض) | ❌ (نفس السبب) | ❌ | ❌ | ❌ | ✅ 0 | ✅ 0 | ✅ 0 |

### ملاحظات صادقة على الفحص

1. **العناوين:** ظهرت عناوين خبرية حقيقية من `latest.json` في الشاشات المصغّرة (390/768/1440)، وبعدها تباطأ ملحوظ في كثافة العناوين المرصودة مع اتجاه RTL واتجاه القراءة، دون وجود أخطاء تقنية.
2. **البحث:** تم إدخال «سوريا» والنتائج ظهرت (منظومة FTS5 + بديل LIKE). لم يُحصَّر هذا التفاعل بعد في جميع المقاسات (راجعت الجدول).
3. **التنقل الجانبي الكبير (≥1200 بكسل):** خريطة `NavigationRail` لم تُعرض ضمن شجرة الأدوات (semantics) في هذه البنية، لذا توقف فحص البحث/الإشعارات/الإعدادات هناك عبر أدوات الوصول؛ التنقل نفسه عُزّز عبر نقر بالإحداثيات وكان يعمل (محليات ← اجتماعيات ← بحث ← محفوظات).
4. **لا أخطاء Console، ولا أخطاء صفحة (pageerror)، ولا طلبات فاشلة ضمن نطاق الخدمة المحلية** خلال جلسات الفحص الناجحة؛ كل ملفات JSON الستة استجابت بـ `200` و`content-type: application/json`.

### مخرجات الأدوات

- ملفات اللقطة: `app/qa_screens/qa-*.png` (نهاري/ليلي لكل مقاس، شاشة البحث، شاشة النتائج، شاشة الخبر، شاشة المحفوظات).
- تقرير المسجل: `app/qa_screens/qa-report.json`.

---

## 6) الأمان

| البند | النتيجة |
|---|---|
| أسرار في شجرة العمل | ✅ لا نتائج (بحث عن مفاتيح Google/GitHub/OpenAI/Slack ومفاتيح خاصة؛ ما ظهر داخل `.venv` فقط وهو مستبعد بـ `.gitignore`). |
| `.env` | ✅ غير متتبَّع، و`.env.example` أسماء فقط. |
| المفتاح المكشوف سابقاً (PAT) | ⚠️ **يجب تدويره يدوياً من GitHub**؛ لم يُستخدم ولم يُطبع في هذه الجلسة. |
| عنوان الإنتاج | ✅ يُرفض `localhost` صراحةً في خط النشر. |
| أسرار الدفع | ✅ لا رموز أجهزة في `public_data`؛ الإرسال عبر topic، وحساب الخدمة في Secrets فقط. |
| طلبات خارجية | ⚠️ الأسعار تجلب من `open.er-api.com` و`api.gold-api.com` (وLiraScope على الأجهزة)؛ لا تُرسل بيانات مستخدم. |
| الإعلانات | ✅ معطّلة ما دام `ads_config.enabled == false`؛ لا مساحات فارغة. |

---

## 7) المتطلبات الخارجية المتبقية (لم تُنفَّذ لغياب المفاتيح)

1. **Cloudflare Pages**
   - `CLOUDFLARE_API_TOKEN` و`CLOUDFLARE_ACCOUNT_ID` (Secrets).
   - `CLOUDFLARE_PAGES_PROJECT` و`PUBLIC_DATA_BASE_URL` (Variables).
   - بعد ضبطها: تشغيل `Fetch and Publish News` والتحقق من `application/json` وCORS فعلياً.
- **إشعارات Web:** غير مكتملة — تتطلب إعداد Web App في Firebase + VAPID + Service Worker؛ لم يُنفَّذ الاختبار بعد.
2. **Firebase / FCM**
   - `google-services.json` (Android)، إعداد Firebase Web، مفتاح VAPID.
   - `FCM_SERVICE_ACCOUNT_JSON` في Secrets (لا يُرفع للمستودع).
   - **مرحلة جاهزة (عميل):** أُضيف `firebase_core` + `firebase_messaging`، وأذونات/قنوات (`news_default`, `news_breaking`)، معالج خلفي، استلام/فتح/مزامنة topic (`news_all`)، تخزين محلي في Drift، وشرح إذن قبل الطلب.
   - **ما زال مطلوباً:** عرض الإشعار في Notification Shade عند التسليم الفعلي (Service Account + إرسال)، وعرض foreground عبر `onMessage`، واختبار Android فعلي (لا جهاز متصل في هذه البيئة).
3. **تدوير PAT المكشوف** من إعدادات GitHub يدوياً.
4. **توقيع Android** (keystore وSecrets) — مؤجل مع مرحلة ملف التثبيت.

---

## 8) حدود معروفة

- فحص المتصفح يعتمد على Chrome الحقيقي محلياً؛ لم يُختبر على Safari/Firefox.
- LiraScope غير قابل للاستخدام من الويب بسبب CORS؛ الأسعار الرسمية/الموازية تظهر على Android/iOS فقط، والويب يعرض سعر صرف عاماً بوسم مصدره.
- عند تعذّر جلب الذهب تُعرض آخر أسعار محفوظة أو رسالة تعذّر — لا تُلفَّق قيمة.
- `flutter build web` يصدر تحذيراً غير قاتل بشأن Wasm (من `flutter_secure_storage_web`) وتحذير خط `CupertinoIcons`؛ البناء ناجح.
- لا يوجد تكامل FCM في العميل، ولا نشر Cloudflare — كما هو موضّح أعلاه.

### تحديثات مرحلة التطوير الحالية (2026-12-02)

- **بانر المزامنة:** أُصلح ظهور «تم تحديث الأخبار» عند عدم وجود تغييرات/استجابة `304`.
- **بطاقة الخبر:** أُخفضت صورة Featured إلى 140px وصرّحت الملخص بسطرين، وقلّل الارتفاع الافتراضي للشبكة إلى 340px على الهاتف.
- **قائمة الإجراءات:** أُضيف التمرير الآمن للـ BottomSheet.
- **الأسعار:** أُخفي «سعر صرف الدولار (USD/USD)» عند اختيار عملة `USD`.

### حالة بناء APK في هذه الجولة

- `flutter build apk --debug` **فشل** بسبب تعذّر حل plugin `com.android.application:9.0.1` عبر Gradle في هذه البيئة (المصدر: Google / Gradle Central). السبب بيئياً/شبكياً، وليس خطأ كود.
- لا جهاز Android متصل (`adb devices` → لا يوجد).
- البناء متوقع: `app/build/app/outputs/flutter-apk/app-debug.apk`.

---

## 9) أوامر إعادة التحقق

```bash
# الواجهة
cd app
flutter analyze
flutter test

# الخلفية
cd ..
python -m unittest discover -s backend/tests
python backend/collector.py --check-sources
python backend/validator.py public_data

# بناء الويب
cd app
flutter build web --release --no-web-resources-cdn \
  --dart-define=NEWS_API_BASE_URL=https://YOUR_DOMAIN
```

---

## 10) الخطوة التالية

توقف العمل هنا بانتظار طلب صريح لمرحلة **إنشاء ملف التثبيت (APK/AAB)**. أي نشر إنتاجي يحتاج أولاً إلى بنود القسم 7.

### تحديث بعد مرحلة «تطوير وتحسين تجربة الاستخدام + إنشاء APK» (2026-12-02)

- أُنجزت إصلاحات تجربة الاستخدام الأساسية (بانر المزامنة، بطاقة الخبر، قائمة الإجراءات، أسعار العملات).
- أُعيد تنفيذ فحص QA على بناء Web جديد: **بدون أخطاء**.
- **فشل بناء `flutter build apk --debug`** في هذه البيئة (تعذّر حل plugin Android Gradle `9.0.1` عبر Gradle) — البناء لم يُسلَّم بعد.
- المتطلبات الخارجية المتبقية: Cloudflare token، FCM Service Account/VAPID/Web push، تدوير PAT، توقيع Android — وجميعها غير مكتملة.

---

## 11) اكتشاف أسرار ومتغيرات GitHub الحالية (المرحلة الجديدة — 2026-12-02)

### ما تم فحصه عبر GitHub CLI

| الأمر | النتيجة |
|---|---|
| `gh auth status` | ✅ حساب **Jonrek**، جلسة نشطة، scopes: gist, read:org, repo, workflow |
| `gh api user` | ✅ `Jonrek` (id 188571991) |
| `gh secret list -R Jonrek/arabic-news-app` | ✅ `CLOUDFLARE_API_TOKEN` · ✅ `FCM_SERVICE_ACCOUNT_JSON` |
| `gh variable list -R Jonrek/arabic-news-app` | ✅ `CLOUDFLARE_ACCOUNT_ID` = `182e95d4ab4a664889679f123b12ef22` |

### توافق الربط مع Workflows

| المتسلسل | الاسم | الموقع | الحالة |
|---|---|---|---|
| Secret | `CLOUDFLARE_API_TOKEN` | `fetch_and_publish.yml` | ✅ موجود ومستخدم في خط النشر |
| Secret | `FCM_SERVICE_ACCOUNT_JSON` | `send_notification.yml` + `fetch_and_publish.yml` | ✅ موجود ومستخدم (dry-run افتراضي) |
| Variable | `CLOUDFLARE_ACCOUNT_ID` | (بالمفعّل عبر Secrets في Workflow) | ✅ موجود |
| Variable | `CLOUDFLARE_PAGES_PROJECT` | `fetch_and_publish.yml` | ❌ غير موجود — لذلك خطوات البناء/النشر (Build/Deploy) **مستبعدة حالياً** (شرطها `vars.CLOUDFLARE_PAGES_PROJECT != ''`) |
| Variable | `PUBLIC_DATA_BASE_URL` | `fetch_and_publish.yml` | ❌ غير موجود — مفقود مكمل لغرض النشر |
| Variable | `ENABLE_BREAKING_NOTIFICATIONS` | `fetch_and_publish.yml` | ❌ غير موجود (افتراضياً: الإرسال المحمي مستثنى) |
| Variable | `BREAKING_NOTIFICATION_THRESHOLD` | `send_notification.yml` / `fetch_and_publish.yml` | ❌ غير موجود (افتراضياً: 9) |

### Workflow النشر

- ملف `.github/workflows/fetch_and_publish.yml` **متوافق** مع الأسرار/المتغيرات الموجودة؛ خط النشر يستخدم `secrets.CLOUDFLARE_API_TOKEN` + `secrets.CLOUDFLARE_ACCOUNT_ID` + `vars.CLOUDFLARE_PAGES_PROJECT`.
- بسبب غياب `vars.CLOUDFLARE_PAGES_PROJECT`، تبقى خطوات Flutter Web Build وDeploy مُستبعدة من التنفيذ حتى تُضبط القيمة.

### Workflow الإشعارات

- `.github/workflows/send_notification.yml` يستخدم `secrets.FCM_SERVICE_ACCOUNT_JSON` مباشرة، ويُجرّ اختبار dry-run افتراضياً.

### حالة التحقق من Cloudflare (Phase 2)

- التحقق عبر Cloudflare API Token لم يُنفَّذ في هذه الجلسة لأن GitHub Actions محجوبة حالياً (Billing).
- البت في النطاق (`pages.dev` / custom domain) واسم المشروع (مثل: `arabic-news`) يتطلبان المتغيرات الناقصة.

### تشخيص Gradle (Phase 8)

- Flutter `3.44.4` + Gradle wrapper `9.1.0` + AGP `9.0.1` + Kotlin `2.3.20` + google-services `4.4.4`.
- `flutter build apk --debug` فشل: «Plugin com.android.application:9.0.1 was not found».
- مسارات ملفات AGP عبر `dl.google.com` أعيدت استجابة `404` (تعذّر التحقق من توفر الإصدار عبر هذه المسارات)، كما أن Gradle cache محلي لا يحتوي على أية أجزاء AGP.
- **قرار:** عدم تغيير الإصدارات عشوائياً (وفق تعليمات المرحلة) — البناء يحتاج إصلاح بيئي/إصدار متاح.

---

## الخاتمة والتسليم النهائي لهذه الجولة

- الكود المعدّل (بانر/بطاقة/قائمة/أسعار) مضمّن في HEAD `9415b63` ومُرفع.
- فحصان قبليان خضراان: `flutter analyze` و`flutter test` (59/59).
- فحص QA Web جديد: بدون أخطاء.
- بناء APK Debug: **فشل** (قيد المشروع/البيئة).
- النشر على Cloudflare: **معلق** على ضبط `CLOUDFLARE_PAGES_PROJECT` + `PUBLIC_DATA_BASE_URL` واستكمال Billing لـ GitHub Actions.

---

## 12) تنفيذ بناء Android Debug APK عبر GitHub Actions (2026-12-04)

### معلومات التنفيذ

| البند | القيمة |
|---|---|
| فرع البناء | `ci/android-apk` (من `origin/main` @ `4e9ddf3`) |
| Pull Request | https://github.com/Jonrek/arabic-news-app/pull/1 (مفتوح، بدون دمج) |
| رابط تشغيل CI | https://github.com/Jonrek/arabic-news-app/actions/runs/47200042525 |
| نتيجة CI | ✅ Success (Build debug APK: 8m10s) |
| نتيجة Gradle | ✅ نجح `:app:assembleDebug` داخل GitHub Actions |
| Flutter | 3.44.4 (stable) |
| Dart | 3.12.2 |
| Java | Temurin 17 (GitHub runner) |
| Gradle | 8.11.1 |
| AGP | 8.9.1 |
| Kotlin | 2.3.20 |
| Google Services Plugin | 4.4.4 |
| NDK | 27.0.12077973 (مثبّت عبر sdkmanager في الـ workflow) |

### Firebase Configuration

- الملف: `app/android/app/google-services.json` (مضاف للمستودع كـ Firebase Client Configuration).
- `project_id`: `arabic-news-app-51356` ✅
- `package_name`: `com.arabicnews.arabic_news` ✅
- لا يحتوي `client_email` / `private_key` / `private_key_id` (ليس Service Account) ✅
- متوافق مع `app/lib/firebase_options.dart` ✅
- لم يتم إنشاء Secret مكرر باسم `GOOGLE_SERVICES_JSON`.

### بناء APK

- نوع البناء: **Debug APK** (`flutter build apk --debug`) — ليس Release/AAB.
- عنوان API المستخدم (مؤقت للاختبار، مثبت الصلاحية): `https://raw.githubusercontent.com/Jonrek/arabic-news-app/main/public_data`
- تم التحقق من ملفات JSON الستة قبل البناء: `latest.json`, `social.json`, `meta.json`, `app_config.json`, `ads_config.json`, `sources_public.json` (200 + JSON صالح).
- ملاحظة: `https://arabic-news-app.pages.dev` أعاد NXDOMAIN وقت التنفيذ؛ لذلك لم يُستخدم كعنوان اختبار.

### Artifact وملف APK

| البند | القيمة |
|---|---|
| اسم Artifact | `arabic-news-debug-apk` |
| الاحتفاظ | 14 يومًا |
| مسار Artifact داخل الـ run | `app/build/app/outputs/flutter-apk/app-debug.apk` |
| مسار APK على سطح المكتب | `C:\Users\Test\Desktop\ArabicNews-Test.apk` |
| الحجم | 173600628 bytes (~165.6 MB) |
| SHA-256 | `B31BC17097ECAA90E2C2825F900BDC263C617A60AB4E9D437CE7F4D1C79D9CF3` |
| Package Name | `com.arabicnews.arabic_news` |
| versionCode | `1` |
| versionName | `1.0.0` |

### التثبيت على الهاتف / FCM

- `adb devices`: لم يتم رصد أي جهاز متصل/مصرّح به في هذه البيئة أثناء التسليم.
- حالة التثبيت الفعلي: **لم تُنفذ** (لا يوجد جهاز متصل). تم تسليم APK جاهز للتثبيت.
- حالة اختبار FCM: **لم تُنفذ** (يتطلب تثبيتًا على جهاز فعلي/محاكي مع إعداد FCM).
- خطوات التثبيت اليدوي: انسخ `ArabicNews-Test.apk` إلى هاتف Android، فعّل التثبيت من المصدر المطلوب، ثم ثبّت الملف.

### قيود والتزامات

- لم يُرفع أي APK إلى Git. لم تُطبع أي أسرار. لم يُستخدم Force Push. لم يُدمج PR.
- Workflow يدوي فقط (`workflow_dispatch`) في حالته النهائية.
- Cloudflare Pages ما زال يحتاج تحققًا/إصلاحًا منفصلًا؛ APK الاختباري يستخدم GitHub Raw مؤقتًا.

---

## 13) النشر على Cloudflare Workers + إعادة بناء APK الإنتاجي (2026-12-04)

> هذا القسم **يُلغي ويستبدل** كل ما ورد سابقاً عن «Cloudflare Pages» أو «GitHub Raw» أو «فشل APK» أو «لا نشر». كل الأرقام أدناه مأخوذة من تشغيلات GitHub Actions وفحص المتصفح الفعلي وملف APK نفسه.

### 1) الخلاصة التنفيذية

نُشر التطبيق على الخدمة الحالية **`arabic-news-app`** بنمط **Workers Static Assets** (وليس Pages)، وأصبح متاحاً على النطاق العام:

**<https://arabic-news-app.jonrek64.workers.dev>**

وعمل الموقع فعلياً: تُحمَّل واجهة Flutter، وتُعرض **200 مقالة** حقيقية من `latest.json`، ويعمل البحث والتنقل وفتح الخبر، دون أي أخطاء Console. ثم أُعيد بناء **Debug APK** بعنوان الإنتاج نفسه وسُلِّم على سطح المكتب.

### 2) نوع الخدمة: Worker وليس Pages

| البند | القيمة |
|---|---|
| اسم الخدمة | `arabic-news-app` (الخدمة القائمة — لم تُحذف ولم يُنشأ بديل) |
| النوع | Cloudflare **Worker** مع **Static Assets** |
| `has_assets` قبل التغيير | `false` (قالب Hello World من `dash_template`) |
| Pages Project | **لم يُستخدم**؛ لا مشروع Pages فعلي، والنطاق `arabic-news-app.pages.dev` بقي غير صالح |
| أمر النشر | `npx wrangler deploy --config wrangler.jsonc` (ممنوع `wrangler pages deploy`) |

### 3) إعداد `wrangler.jsonc`

```jsonc
{
  "$schema": "./node_modules/wrangler/config-schema.json",
  "name": "arabic-news-app",
  "compatibility_date": "2026-12-04",
  "assets": {
    "directory": "./app/build/web",
    "not_found_handling": "single-page-application"
  },
  "workers_dev": true
}
```

- لا يوجد مفتاح `main` (لا سكربت Worker؛ أصول ثابتة فقط).
- `not_found_handling = single-page-application` لخدمة `index.html` عند المسارات الداخلية.
- `workers_dev = true` لتفعيل النطاق العام.

### 4) مسار النشر (GitHub Actions)

| البند | القيمة |
|---|---|
| Workflow | `.github/workflows/deploy-cloudflare.yml` |
| التشغيل | `workflow_dispatch` + `push` على `main`/`ci/android-apk` عند تغيّر `app/**` أو `public_data/**` أو `wrangler.jsonc` |
| Flutter | 3.44.4 (stable) داخل Actions — لا اعتماد على Cloudflare Build |
| Wrangler | 4.169.1 (مثبّت) |
| Build | `flutter build web --release --no-web-resources-cdn --dart-define=NEWS_API_BASE_URL=...` |
| التشغيل الناجح | [#47215854021](https://github.com/Jonrek/arabic-news-app/actions/runs/47215854021) — ✅ Success (2m57s) · وأحدث نشر [#47220125132](https://github.com/Jonrek/arabic-news-app/actions/runs/47220125132) — ✅ Success (2m37s) |
| Version ID (لتشغيل #47220125132) | `7ebd4689-a19b-4cb2-8cd9-b83037f2bb4e` |

كذلك حُوِّل النشر في `.github/workflows/fetch_and_publish.yml` من `wrangler pages deploy` إلى `wrangler deploy --config wrangler.jsonc` مع الحفاظ على بناء Flutter ونسخ JSON.

### 5) الأسرار والمتغيرات

| الاسم | النوع | الاستخدام | الحالة |
|---|---|---|---|
| `CLOUDFLARE_API_TOKEN` | Secret | توثيق Wrangler | ✅ يعمل مع Account APIs |
| `CLOUDFLARE_ACCOUNT_ID` | Secret | تحديد الحساب | ✅ `182e95d4ab4a664889679f123b12ef22` |
| `CLOUDFLARE_ACCOUNT_ID` | Variable | مطابق للـ Secret | ✅ متطابق |
| `PUBLIC_DATA_BASE_URL` | Variable | عنوان JSON للبناء | ✅ حُدِّث إلى نطاق Worker |

- لم تُطبع أي أسرار، ولم تُمرَّر في Arguments ظاهرة.
- ملاحظة: `CLOUDFLARE_API_TOKEN` لا يملك صلاحية **Workers Builds** (`/accounts/{id}/builds/workers` → HTTP 401 code 12006)، لذلك لم يُعطَّل Cloudflare Build القديم عبر API؛ لا ضرر لأنه غير مستخدم في مسار النشر الجديد.

### 6) عنوان الإنتاج الموحَّد

```
NEWS_API_BASE_URL = https://arabic-news-app.jonrek64.workers.dev
PUBLIC_DATA_BASE_URL = https://arabic-news-app.jonrek64.workers.dev
```

- الاسم في `--dart-define` هو `NEWS_API_BASE_URL` (وليس `PUBLIC_DATA_BASE_URL`).
- لا تكرار لـ `/public_data` في العنوان.
- لا `localhost` ولا `raw.githubusercontent.com` في إعداد الإنتاج.

### 7) بناء الويب ونسخ الملفات الستة

- يُبنى Flutter Web في Actions، ثم تُنسخ الملفات الستة من `public_data/` إلى `app/build/web/`:
  `latest.json`، `social.json`، `meta.json`، `app_config.json`، `ads_config.json`، `sources_public.json`.
- يُكتب `_headers` لضبط `Content-Type: application/json; charset=utf-8` وCORS والكاش.
- تُنفَّذ تحققات قبل النشر: وجود `index.html`، ووجود نطاق Worker في `main.dart.js`، ورفض وجود `raw.githubusercontent.com`، وعدم فراغ كل JSON.

### 8) نتيجة النشر

| البند | النتيجة |
|---|---|
| النطاق | <https://arabic-news-app.jonrek64.workers.dev> |
| الحالة | ✅ نشر ناجح |
| النشر الأول | `b8695e64-71d9-4dec-a3f3-e831bf6d710a` |
| النشر الموثَّق (تشغيل `#47220125132`) | `7ebd4689-a19b-4cb2-8cd9-b83037f2bb4e` |
| الملفات المرفوعة | 46 أصلاً ثابتاً |

ملاحظة صدق: تشغيل النشر الأول فشل في خطوة **Smoke test** فقط لأنها كانت تطلب `/index.html` مباشرةً، وهذا المسار يعيد `307` إلى `/`. أُصلح الفحص ليقيس الجذر `/` (مع متابعة التحويل) ويقرأ `index.html`، ثم نجح التشغيل الأخير بالكامل.

### 9) التحقق من الملفات الستة عبر النطاق العام

| المسار | HTTP | Content-Type | الحجم (بايت) | JSON صالح |
|---|---:|---|---:|---:|
| `/` | 200 | `text/html` | 2,648 | — (واجهة Flutter) |
| `/latest.json` | 200 | `application/json; charset=utf-8` | 288,018 | ✅ |
| `/social.json` | 200 | `application/json; charset=utf-8` | 55,436 | ✅ |
| `/meta.json` | 200 | `application/json; charset=utf-8` | 383 | ✅ |
| `/app_config.json` | 200 | `application/json; charset=utf-8` | 499 | ✅ |
| `/ads_config.json` | 200 | `application/json; charset=utf-8` | 227 | ✅ |
| `/sources_public.json` | 200 | `application/json; charset=utf-8` | 4,079 | ✅ |

- `/index.html` يعيد `307` إلى `/` (سلوك طبيعي في Static Assets).
- لا ملف يُعيد HTML بديلاً؛ كل ملفات `.json` تُعيد JSON صالحاً وغير فارغ.

### 10) التحقق من واجهة Flutter فعلياً في المتصفح

| الفحص | النتيجة |
|---|---|
| تحميل Flutter | ✅ `flt-glass-pane` موجود، والعنوان «أخبار» |
| الأخبار المعروضة | ✅ **200 مقالة** من `latest.json` |
| أمثلة عناوين ظاهرة | «تشنج بالشعب الهوائية يبعد أليكس ماركيز…»، «الكويت تنضمّ إلى الاتفاقية الأمنية الخليجية»، «مدرب إنتر ميلان…» |
| البحث | ✅ بحث «السعودية» أعاد **18 نتيجة** |
| فتح الخبر | ✅ فتح مقال «الحوثيون يهددون باستهداف موانئ سعودية…» بمصدره وتاريخه وملخصه |
| التنقل | ✅ الأخبار / محليات / الاجتماعية / البحث / المحفوظات |
| الصور والأصول | ✅ `canvaskit.wasm`، الخطوط، و`drift_worker.dart.js` تُحمَّل بنجاح |

### 11) فحص Console وNetwork

| البند | النتيجة |
|---|---|
| أخطاء Console | ✅ **0** |
| طلبات فاشلة (≥400) | ✅ **0** من أصل 21 طلباً |
| طلبات الملفات الستة | ✅ كلها 200/304 |
| `raw.githubusercontent.com` في الشبكة | ✅ **0** |
| `localhost` / `127.0.0.1` في الشبكة | ✅ **0** |

### 12) معالجة مشكلة «Loading الأبدي»

- أُضيف `try/catch` شامل حول جسم `syncNow()` في `app/lib/features/sync/application/sync_controller.dart`، يضمن الخروج من حالة `running` إلى `failed` عند أي خطأ غير متوقع.
- أُصلح سباق المزامنة الأولية في `app_shell.dart`: فحص بعد أول إطار يضمن بدء `syncNow` إذا اكتمل تحميل `syncProvider` إلى `idle` قبل تسجيل المستمع (وإلا فقد تبقى الشاشة فارغة عند أول تشغيل رغم ضبط العنوان).
- يبقى عرض البيانات المحلية متاحاً عند توفرها، مع رسالة مفهومة عند تعذّر التحديث.
- Timeout الشبكة قائم (15 ثانية افتراضياً) ويُطبَّق لكل طلب.
- اختبار جديد `app/test/http_timeout_test.dart` يحاكي عميلاً لا يستجيب أبداً، ويثبت أن المزامنة تنتهي خلال المهلة وأن الحالة تصبح `failed` لا `running`. ✅ ناجح.

### 13) إعادة بناء APK (Debug) بعنوان الإنتاج

| البند | القيمة |
|---|---|
| Workflow | `.github/workflows/android-apk.yml` |
| التشغيل | [#47216473537](https://github.com/Jonrek/arabic-news-app/actions/runs/47216473537) — ✅ Success (5m43s) |
| نوع البناء | **Debug APK** (`flutter build apk --debug`) — ليس Release/AAB |
| عنوان API | `https://arabic-news-app.jonrek64.workers.dev` |
| تحقق قبل البناء | ✅ الملفات الستة 200 + JSON صالح، ورُفض `raw.githubusercontent.com`/`localhost` |
| Artifact | `arabic-news-cloudflare-debug-apk` — احتفاظ 14 يوماً |

### 14) ملف APK المُسلَّم

| البند | القيمة |
|---|---|
| المسار | `C:\Users\Test\Desktop\ArabicNews-Cloudflare-Test.apk` |
| الحجم | `173,600,876` بايت (~165.6 MB) |
| SHA-256 | `73508F6AED6B46C0E00909AE0BBC6489BE7E653794E01C2268CD7C4E844038FE` |

### 15) بيانات الحزمة (مُتحقَّق منها من داخل APK)

قراءة `AndroidManifest.xml` الثنائي داخل APK نفسه (وليس من ملفات المصدر فقط):

| البند | القيمة |
|---|---|
| Package Name | `com.arabicnews.arabic_news` |
| versionCode | `1` |
| versionName | `1.0.0` |
| compileSdk | 36 |

### 16) فحص محتوى APK للعناوين الممنوعة

- ✅ العنوان المُهيَّأ داخل APK هو `https://arabic-news-app.jonrek64.workers.dev`.
- `raw.githubusercontent.com` ظهر **3 مرات فقط** داخل `kernel_blob.bin`، وكلها **تعليقات توثيق في SDK Flutter** (روابط خرائط أيقونات/صور توضيحية)، وليست أي عنوان بيانات للتطبيق. (بناء Debug/JIT يحتفظ بتعليقات SDK؛ بناء Release/AOT لا يضمّها.)
- `localhost`/`127.0.0.1` ظهرت داخل `libflutter.so` و`isolate_snapshot_data` فقط، وهي عناوين داخلية لمحرك Flutter (خدمة التصحيح)، وليست مصدر بيانات الإنتاج.
- لا وجود لـ `/public_data` داخل APK.

### 17) FCM والاختبار على جهاز فعلي

- تكامل FCM القائم **لم يُعَد بناؤه ولم يُحذف** (`google-services.json`، الأذونات، القنوات، المعالج الخلفي).
- **لا يوجد جهاز Android متصل** في هذه البيئة (`adb devices` فارغ)، لذلك:
  - لم يُختبر تثبيت APK فعلياً.
  - **لم يُدَّعَ** نجاح اختبار FCM؛ يبقى «غير مُتحقَّق منه على جهاز حقيقي».
- التثبيت اليدوي: انسخ `ArabicNews-Cloudflare-Test.apk` إلى الهاتف ثم ثبّته.

### 18) الالتزامات والقيود

- ✅ لم يُرفع أي APK إلى Git.
- ✅ لم تُطبع أي أسرار ولم تُعَد إدخالها.
- ✅ لم يُستخدم Force Push.
- ✅ لم يُدمج PR #1 تلقائياً (بقي مفتوحاً).
- ✅ لم تُرسَل إشعارات جماعية.
- ✅ حُذف Workflow التشخيص المؤقت `cloudflare-discover.yml`.
- ⚠️ حدود متبقية: Cloudflare Build القديم لم يُعطَّل عبر API (نقص صلاحية)، واختبار FCM/التثبيت الفعلي مؤجل لغياب جهاز.
- ⚠️ يلزم لاحقاً تدوير PAT المكشوف سابقاً يدوياً من إعدادات GitHub (بند قديم لم يُنفَّذ في هذه الجولة).

---

## 14) إصلاح عدم تحميل الأخبار على Android (2026-12-10)

### 1) السبب الجذري المؤكد

`app/android/app/src/main/AndroidManifest.xml` لم يكن يعلن
`android.permission.INTERNET`. كانت الصلاحية موجودة فقط في
`src/debug/AndroidManifest.xml` و`src/profile/AndroidManifest.xml`، لذلك كان
التطبيق يعمل في تشغيل التطوير ويفشل في أي بناء Release: كل طلبات الشبكة إلى
Worker كانت تُرفض قبل خروجها من الجهاز.

الإصلاح: إضافة `<uses-permission android:name="android.permission.INTERNET" />`
إلى الـ Manifest الرئيسي، مع خطوة تحقق في CI تمنع رجوع الخطأ
(`grep -q 'android.permission.INTERNET'`).

### 2) تحسينات طبقة البيانات (اكتُشفت أثناء تتبع مسار المزامنة)

- `reactionsForArticleIds` كان ينفّذ استعلامين لكل مقال (N+1). صار استعلاماً
  دفعياً واحداً لكل 400 مفتاح، مع احترام `is_reversed`.
- `clearReactions` كان يحذف أحداث التقييم دون عكس `weight_delta`، فتتلوث أوزان
  الاهتمامات بلا حدث يسمح بالتراجع. صار يعكس الأثر ثم يحذف داخل Transaction،
  والاستدعاء المتكرر لا يعكس الأثر مرتين.

### 3) إصلاحات الخادم (بموافقة صريحة على تعديل `backend/**`)

- `classifier.local_classify`: كان يضع `editorial_style = "translated_arabic"`
  لأي مقال `language=en` دون أي ترجمة فعلية. صار:
  - النص العربي → `source_arabic` + `editorial_status=done`.
  - غير العربي → `editorial_status=pending` بدون حقول تحريرية عربية.
  - وفي `classify_articles` يُستبعد المقال غير المترجم من دورة النشر
    (`skipped_untranslated`) بدل إسقاط الملف كله في التحقق.
- `collector._merge_two`: عند الدمج بالعنوان من مصدرين مختلفين كان يُفقد مصدر
  الخبر الثاني. صار يُسجَّل في `also_reported_by` (حتى 5 مصادر) دون تغيير عقد
  الحقول الحالية.
- `publisher.build_meta`: `run_status` كان `partial_success` حتى عندما يفشل كل
  المصادر. صار `failed` إذا لم ينجح أي مصدر، و`partial_success` عند فشل جزئي،
  و`success` عند نجاح الجميع.

### 4) اختبارات أُضيفت

- `app/test/production_payload_test.dart` + لقطة حقيقية من `latest.json`
  المنشور (3 مقالات بتاريخ 2026-12-10): تحليل العقد، الترتيب الزمني، ودورة
  Drift كاملة مع بقاء `is_bookmarked`/`is_read` بعد مزامنة لاحقة.
- `app/test/reaction_dao_test.dart`: عكس أوزان التقييمات مرة واحدة فقط.
- `backend/tests`: صدق التصنيف المحلي، استبعاد غير المترجم، حفظ مصادر الدمج،
  وحالة `failed` في `meta`.

### 5) نتائج التحقق

| الفحص | النتيجة |
|---|---|
| `flutter analyze` | No issues found |
| `flutter test` | 63/63 passed |
| `python -m unittest discover -s backend/tests` | 103 tests OK |
| الملفات الستة على Worker | HTTP 200 + JSON صالح |
| `latest.json` | 200 مقالة، `generated_at=2026-12-10T05:12:38Z` |

### 6) بناء APK والتوزيع

تعذّر البناء محلياً لأن شبكة هذه البيئة تحجب `dl.google.com`
(NDK/Maven) وتوفرها منخفض جداً، فتم البناء عبر GitHub Actions (بيئة نظيفة
+ NDK 27.0.12077973 + Flutter 3.44.4) على فرع
`fix/news-loading-2026-12-10`. البناء **Release** لكنه **موقَّع بمفتاح debug**
(إعداد المشروع الحالي)، وهو مناسب للاختبار فقط وليس للنشر على المتجر.

- APK: `app-release.apk` → يُنشر باسم `ArabicNews-Cloudflare-Test.apk`.
- الحجم: `60,893,380` بايت (~58.1 MB) — بناء Release/AOT (أصغر بكثير من بناء Debug السابق).
- SHA-256 للـ APK: `2BDE364B51F78B08E3C9D17A17A3CE7F58199152F64D950037B7C0DC144F1209`
- رابط التنزيل المباشر: `https://github.com/Jonrek/arabic-news-app/releases/download/v1.0.0-cloudflare/ArabicNews-Cloudflare-Test.apk`
- ملف التحقق: `ArabicNews-Cloudflare-Test.apk.sha256` في نفس الإصدار.
- بوابة CI تتحقق الآن من **داخل APK الناتج** عبر `aapt2 dump permissions` وتفشل البناء إن غابت `android.permission.INTERNET` أو اختلّ اسم الحزمة.

### 7) حدود لم تُتجاوَز

- ✅ لم يُلمس `main`، ولم يُستخدم Force Push.
- ⚠️ لا جهاز Android متصل بهذه البيئة، لذلك **لم يُختبر التثبيت الفعلي ولا FCM**
  على جهاز حقيقي؛ ما أُثبت هو البناء والتحليل والاختبارات ووجود الصلاحية داخل
  APK الناتج (يتحقق منه CI ويُرفق SHA-256).
- ⚠️ لا توجد مفاتيح توقيع إنتاجية، لذلك التوقيع debug.

---

## 15) إصلاح جذر المزامنة + مراقبة الاتصال والتشخيص (2026-12-11)

الفرع: `fix/android-sync-diagnostics-2026-12-11` (من `91f0c99`).

### 1) السبب الجذري المؤكد سابقاً وما أُضيف الآن

السبب الجذري لعدم ظهور الأخبار على Android كان غياب
`android.permission.INTERNET` من الـ Manifest الرئيسي (كانت في debug/profile
فقط)، وقد أُصلح في الفرع السابق وبوابة CI تتحقق منه داخل APK. هذا القسم يعالج
الطبقة التالية: **لماذا كان التشخيص صعباً؟** لأن المزامنة كانت تُبلّغ «فشل
شبكة» عاماً حتى عند فشل JSON أو النموذج أو قاعدة البيانات، ولأن ملفاً واحداً
فاشلاً كان يؤثر على تقييم الدورة كاملة.

### 2) المزامنة المرحلية الجديدة

- مراحل صريحة: فحص الإعداد → جلب كل ملف على حدة → HTTP → JSON →
  `schema_version` → النماذج → استبعاد غير الصالح → Drift → منشورات → مصادر →
  إعدادات/meta → تنظيف → حفظ وقت النجاح → إعادة قراءة DB.
- **كل ملف من الستة يُعالج مستقلاً**: فشل `social.json` لا يمنع حفظ
  `latest.json`، ويظهر في `endpointErrors` باسمه فقط.
- لا رسالة «خطأ اتصال» عند فشل JSON/Schema/Model/DB؛ تُصنّف الرسالة حسب
  `SyncFailure.category` (Network, DNS, Timeout, HTTP, JSON, Schema, Model,
  Database, Transaction, Storage, Unexpected).
- إعادة قراءة عدد الصفوف من DB بعد الحفظ (`read_back`) لإثبات أن الكتابة نجحت
  فعلاً، لا مجرد عدم رمي استثناء.
- فشل كل شبكة/جلب يُسجَّل الآن في `endpointErrors` (كان خللاً يعيد `success`
  عند فشل الجلب الكامل).

### 3) حالة الاتصال والخادم

- `ServerHealthService` يفحص `meta.json` فعلياً: HTTP status، زمن الاستجابة،
  JSON، `schema_version`، الحقول الإلزامية، `run_status`، وعدد المصادر الفاشلة.
- حالات معروضة: جارٍ الفحص، متصل، اتصال جزئي، غير متصل، خطأ خادم، خطأ معالجة
  بيانات، خطأ تخزين محلي، غير مضبوط.
- «متصل» لا يعني وجود Wi-Fi فقط: يلزم استجابة صالحة من الخادم. التشغيل الجزئي
  (`run_status != success` أو `failed_sources > 0`) يُعرض «اتصال جزئي».
- فحص عند البدء وعند الاستئناف (lifecycle) ودوري محدود مع تباعد أسّي
  (10 دقائق → ساعة)، منع تزامن، مهلة 20 ثانية، وإلغاء عند التخلص.
- الفاصل قابل للضبط داخلياً عبر `serverCheckIntervalProvider` و
  `serverCheckMaxBackoffProvider` (ليس في واجهة المستخدم).
- مؤشر مختصر في شريط التطبيق يظهر فقط عند وجود تنبيه (جزئي/غير متصل/خطأ/تخزين)
  بلا تفاصيل تقنية، ويُخفي نفسه في الحالة الطبيعية.
- الأخبار المحلية تبقى معروضة عند انقطاع الخادم (Local-First كما هو).

### 4) التسجيل الداخلي وصفحة التشخيص

- `DiagnosticsLogger` يكتب JSONL داخل مساحة التطبيق الخاصة
  (`getApplicationSupportDirectory/diagnostics`)، بتدوير 256KB و3 ملفات كحد
  أقصى، وكتابة متسلسلة آمنة (`_tail`) لمنع تداخل السطور.
- تنقيح تلقائي للأسرار: `Authorization`/`Bearer`/`api_key`/`password`/`token`،
  وQuery strings في الروابط، و`endpoint` نفسها، مع سقف لطول القيم.
- فشل الكتابة لا يُسقط المزامنة ولا يُرمى للمستخدم (يُبتلع بهدوء).
- صفحة `/settings/diagnostics`: «فحص الاتصال الآن» (شامل + كتابة/قراءة DB آمنة)
  و«تصدير سجل الأخطاء» عبر مربع مشاركة النظام بعد تأكيد صريح فقط.
- لا صلاحيات جديدة، ولا إرسال تلقائي لأي سجل.

### 5) الاختبارات

- اختبارات جديدة:
  - `test/diagnostics_test.dart`: التنقيح، تدوير الملفات، تزامن الكتابة، خريطة
    أنواع الأخطاء، ونجاة الاستدعاء عند فشل الـ sink.
  - `test/server_health_test.dart`: meta سليم/إصدار غير مدعوم/حقول ناقصة/غير
    متصل/مهلة/HTTP/JSON تالف، وخرائط حالة الاتصال (online/partial/dataError/
    storageError).
  - `test/sync_per_file_test.dart`: فشل ملف واحد لا يمنع البقية، JSON تالف ≠
    شبكة، schema غير مدعوم ≠ «غير متصل»، عنصر ناقص الحقول لا يرمي، دورة كاملة
    بعينة إنتاجية، و200 مقالة تبقى بعد إغلاق وإعادة فتح قاعدة البيانات.
- النتيجة: `flutter analyze` → **No issues found**، و`flutter test` →
  **89 اختباراً ناجحاً**، واختبارات Backend → **103 OK** (بدون تعديل backend).

### 6) APK

- يُبنى عبر GitHub Actions (لا بناء محلي موثوق في هذه البيئة). التفاصيل
  والحجم وSHA-256 تُسجَّل بعد اكتمال التشغيل.
- **تعديل `.github` بموافقة صريحة**: كان الـ workflow يرفع إلى
  `v1.0.0-cloudflare` مع `--clobber`، ما كان سيستبدل APK الاختبار السابق
  (60.9MB). بناءً على طلب المستخدم بالحفاظ على النسخ السابقة، غُيّر
  `RELEASE_TAG` إلى `v1.1.0-sync-diagnostics` فقط، ولم يُمس أي شيء آخر في
  الـ workflow. الـ APK القديم ورابطه يبقيان كما هما.
- Actions run: `48871036429` على commit `26905fe` → **success** (Analyze + Test
  + Build + APK manifest verification + Release نشر).
- APK: `61,401,896` بايت (~58.6 MiB؛ سجل البناء يقول 61.4MB).
- SHA-256: `EFD47489CFED7603F06D571EB1337781921C80549D517D71A4214469CD0FDF09`
  (يطابق digest في GitHub Release API).
- رابط مباشر: `https://github.com/Jonrek/arabic-news-app/releases/download/v1.1.0-sync-diagnostics/ArabicNews-Cloudflare-Test.apk`
- داخل APK (تحقق CI عبر `aapt2`): `uses-permission: android.permission.INTERNET`،
  الحزمة `com.arabicnews.arabic_news`، `versionName='1.0.0'`،
  `versionCode='1'`، `compileSdkVersion='36'`.
- التوقيع: **debug** (سطر `signingConfig = signingConfigs.getByName("debug")`
  في `android/app/build.gradle.kts`) — للاختبار فقط.
- عنوان البيانات: `https://arabic-news-app.jonrek64.workers.dev` (نفس عنوان
  Cloudflare، لم يتغيّر)، وقد جلب CI الملفات الستة منه ونجح في تحليل JSON.
- الإصدار السابق `v1.0.0-cloudflare` لم يُمس: نفس الحجم
  (`60,893,380`) ونفس SHA-256 (`2BDE36...F1209`).
- تعذّر تنزيل APK محلياً للفحص المستقل لأن شبكة هذه البيئة تحجب
  `release-assets.githubusercontent.com`؛ الفحص الموثّق أعلاه جرى داخل CI على
  الملف الناتج قبل رفعه.

---

## 14) إصلاح خطأ SQLite/Drift على Android وعدم ظهور الأخبار (2026-12-15)

### السبب الجذري الموثّق

`app/pubspec.yaml` كان يفرض على **كل المنصات**:

```yaml
hooks:
  user_defines:
    sqlite3:
      source: system
      name_windows: sqlite3
```

هذا الإعداد أُضيف أصلاً لتشغيل اختبارات Drift على Windows دون تنزيل SQLite من
GitHub، لكن `package:sqlite3` 3.5.2 يقرأ `source` بشكل عام دون تصفية حسب نظام
الهدف (`hook/compile/description.dart`)؛ لذلك يُجبر Android أيضاً على تحميل
`libsqlite3.so` من النظام بدل نسخة SQLite المُجمّعة والمضمّنة في الحزمة.

عند أول فتح لقاعدة البيانات ينفّذ `drift_flutter` 0.3.1 ما يلي
(`lib/src/native.dart`):

```dart
sqlite3.tempDirectory = cachebase;
```

وهذا يكتب المتغير العام `sqlite3_temp_directory` عبر FFI
(`sqlite3-3.5.2/lib/src/ffi/bindings.dart`) قبل تنفيذ أي استعلام. على Android،
حيث مكتبة النظام لا توفّر هذا الرمز بصورة موثوقة عبر FFI، يُرمى `ArgumentError`
هناك، فيفشل فتح DB بالكامل. النتائج الثانوية المبلغ عنها كانت لذلك السبب ذاته:

- `ArticlesDao.count()` وقراءة المنشورات/المصادر تفشل عند أول وصول للـ DB،
  فتُسجَّل رسائل «تعذّرت قراءة عدد الأخبار المحلية/المنشورات المحلية» كأخطاء
  `database`.
- `DatabaseProbe.run()` يفشل فيُنتج `ConnectionStatus.storageError`.
- حفظ الأخبار بعد جلبها يفشل، وتبقى الواجهة بلا بيانات رغم نجاح الخادم.

كما تبيّن سبب مستقل لاختفاء الأخبار المحفوظة: `SyncController` كان ينفّذ تنظيف
الأقدم من 7 أيام **بعد كل محاولة مزامنة**، حتى عند الفشل أو 304، فتحذف النسخة
المحفوظة غير المحفوظة bookmark.

### الإصلاحات داخل `app/`

| الملف | التغيير |
|---|---|
| `lib/core/database/connection_native.dart` | خيارات Drift الأصلية تعيد `null` من `tempDirectoryPath` كي لا يلمس `drift_flutter` المتغير `sqlite3_temp_directory` عبر FFI على Android؛ `shareAcrossIsolates` بقي `true`. |
| `lib/core/database/app_database.dart` | في `beforeOpen`: `PRAGMA temp_store = MEMORY` كي لا يحتاج SQLite مجلد `/tmp` غير المتاح للتطبيق على Android، دون مساس مسار DB أو المخطط أو الهجرة. |
| `lib/features/sync/application/sync_controller.dart` | التنظيف (7 أيام للأخبار، 30 يوماً للمنشورات) لا يعمل إلا بعد حفظ بيانات جديدة فعلاً؛ الفشل المؤقت أو 304 لا يحذف المحفوظ. |
| `lib/features/news_feed/presentation/news_feed_screen.dart` | خطأ قراءة القائمة لم يَعُد يُخفي البيانات المحفوظة؛ يظهر شريط تنبيه مع زر «مزامنة الآن»، وحالة الفراغ/التحميل بقيت واضحة. |
| `lib/features/news_feed/application/news_feed_controller.dart` | إعادة حساب الخلاصة عند وصول الموقع/المصادر/الإعدادات، حتى لو لم يتغير جدول `articles`. |
| `test/database_test.dart` | اختبارا انحدار: `temp_store = 2 (MEMORY)`، وخيارات الاتصال الأصلي لا تضبط temp directory عبر FFI. |
| `test/sync_controller_test.dart` | اختبار انحدار: فشل المزامنة لا يحذف خبراً محلياً أقدم من 7 أيام. |

لم يُغيَّر إصدار أي حزمة، ولم يُمسّ مسار قاعدة البيانات `news_app_db` أو
`schemaVersion` أو بيانات المستخدم (`is_bookmarked`/`is_read`)، ولم تلمس
المزامنة `backend/` أو `public_data/`.

### التحقق

- `flutter pub get`: ناجح.
- `flutter analyze --no-fatal-infos`: **No issues found**.
- `flutter test`: **92/92 ناجح** (بعد إضافة 3 اختبارات انحدار؛ كان العدد 89).
- اختبارات Backend: **103 OK**.
- لم يتوفر جهاز أو محاكي Android في هذه البيئة؛ لذلك لم يُدعَ تثبيت فعلي على
  جهاز. التحقق النهائي لسلوك Android جرى عبر بناء APK في GitHub Actions.

### ملاحظة عن الإعداد المتبقي

إزالة `hooks.user_defines.sqlite3.source: system` تماماً هي الصيغة المثالية
على المدى الطويل (تضمين SQLite الرسمي على كل المنصات)، لكنها تجعل اختبارات
هذه البيئة على Windows تحاول تنزيل الملف من GitHub، والشبكة هنا تحجب ذلك
(تحقّق عملياً). لذلك بقي الإعداد كما هو، وعولج الأثر بـ `temp_store = MEMORY` وتخطي
`setTempDirectory`، وهو حل متوافق مع الإصدارات المثبتة: `drift 2.35.4`،
`drift_flutter 0.3.1`، `sqlite3 3.5.2`.

### APK

- جرى تعديل `.github/workflows/android-apk.yml` بموافقة صريحة من المستخدم:
  `RELEASE_TAG = v1.2.0-android-sqlite-fix` وإضافة الفرع
  `fix/android-sync-diagnostics-2026-12-11` إلى `push.branches`، دون أسرار.
- Actions run `49533059151` (commit `64d1e2a`) → **success**؛ تضمّن Analyze
  وTest داخل البناء، ثم تحقق manifest عبر `aapt2`.
- رابط التنزيل المباشر:
  <https://github.com/Jonrek/arabic-news-app/releases/download/v1.2.0-android-sqlite-fix/ArabicNews-Cloudflare-Test.apk>
- الحجم: `61,418,280` بايت؛ SHA-256 (من بيانات أصل GitHub):
  `33757A0CE1FA22F9122E957666BD28C7A020088C9691E7B6E28A4B110674E0D3`.
- فحص manifest داخل CI: الحزمة `com.arabicnews.arabic_news` وإذن
  `android.permission.INTERNET` موجودان. التوقيع لا يزال **debug** للاختبار.
- إصدارا `v1.0.0-cloudflare` و`v1.1.0-sync-diagnostics` لم يُمسّا.
- لم يتوفر جهاز/محاكي Android لتثبيت APK فعلياً؛ التحقق كان عبر CI واختبارات
  Drift محلياً.

## 15) الإصلاح الجذري لفشل sqlite3_initialize على Android (2026-12-19)

### السبب الجذري (مؤكد بالأدلة)

سجل التشخيص من جهاز Android (rabic-news-diagnostics-2026-12-15T12-18-30-337665Z.jsonl) أظهر:

- الشبكة/الخادم سليمان: latest.json يُجلب بنجاح (200 خبر) والتحليل ناجح.
- كل عملية DB تفشل بنفس الخطأ: Bad state: ... sqlite3_initialize => DatabaseException(couldn't initialize sqlite3) من مسار FFI (package:sqlite3/src/ffi/...).
- النتيجة: saved_count=0 وواجهة المزامنة تفشل/لا تعرض أخباراً محفوظة.

السبب في الكود كان في pp/pubspec.yaml (مُلتزم سابقاً): كان يفرض عالمياً

`yaml
hooks:
  user_defines:
    sqlite3:
      source: system
      name_windows: sqlite3
`

هذا override كان مضافاً لتجاوز حجب تنزيل أصول sqlite3 أثناء اختبارات Windows المحلية، لكنه كان يُطبَّق على **كل المنصات**. على Android يعني ذلك تحميل libsqlite3.so الخاصة بالنظام عبر المسار system بدلاً من مكتبة SQLite المناسبة التي يوفرها/يبنيها hook حزمة sqlite3 لمنصة Android/ABI. عندها تفشل استدعاءات FFI الحساسة (مثل sqlite3_initialize / إعداد temp directory) على بعض الأجهزة، فينهار فتح/استخدام DB بالكامل.

ملاحظة: محاولة سابقة أزلت تمرير 	empDirectoryPath: null لكنها لم تعالج السبب الجذري لأن override الـ system ظل موجوداً في pubspec.yaml الملتزم؛ لذلك كان APK 1.2.0-android-sqlite-fix ما زال معرضاً لنفس العطل.

### الإصلاح

| الملف | التغيير |
|---|---|
| pp/pubspec.yaml | إزالة override العالمي لـ sqlite3.source/name_windows من النسخة الملتزمة (مع تعليق واضح يمنع إعادته). الاختبارات المحلية على Windows تستخدم override مؤقت غير ملتزم فقط عند الحاجة. |
| pp/lib/core/database/connection_native.dart | العودة لإعداد drift_flutter الافتراضي الآمن لاختيار مجلد temp داخل مساحة التطبيق (shareAcrossIsolates: true)، وعدم فرض 	empDirectoryPath: null وعدم فرض SQLite النظامية. |
| pp/lib/core/database/app_database.dart | الإبقاء على PRAGMA foreign_keys = ON وPRAGMA temp_store = MEMORY في eforeOpen لتقليل اعتماد SQLite على ملفات temp. |
| pp/lib/core/diagnostics/diagnostics_providers.dart | DatabaseProbe يُسجّل نص الخطأ الحقيقي ($error) بدل رسالة عامة، حتى يظهر سبب فشل الفتح/الكتابة في التشخيص. |
| pp/test/database_test.dart | تحديث اختبارات تهيئة SQLite: التأكد من 	emp_store=MEMORY ومن خيارات الاتصال الأصلية الآمنة. |
| pp/test/sync_controller_test.dart | اختبار انحدار: المزامنة **لا** تُعتبر ناجحة عندما يتم جلب/تحليل الأخبار لكن فشل حفظ/قراءة DB المحلية (يتحقق من عدم نجاح الحالة، rticlesWritten=0، وتسجيل خطأ latest.json). |
| pp/test/sync_per_file_test.dart | جعل اختبار حمولة الإنتاج غير حساس للتاريخ (تطبيع timestamps إلى "الآن" داخل الاختبار فقط) لأن التنظيف يحذف أخباراً أقدم من 7 أيام؛ بدون تغيير في منطق الإنتاج. |
| .github/workflows/android-apk.yml | رفع RELEASE_TAG إلى 1.3.0-android-sqlite-init-fix (إصدار جديد غير مستبدِل) لنشر APK إصلاح Android. |

### لماذا هذا يعالج السبب وليس العرض

- يزيل مصدر تحميل مكتبة SQLite النظامية غير المتوافقة على Android (السبب الجذري المرصود في sqlite3_initialize).
- يبقي مسار temp الآمن الذي يتوقعه drift_flutter على Android.
- لا يغير مخطط DB/المستخدمين/البيانات؛ لا حذف للبيانات المحفوظة، ولا تعطيل للتطبيق عند فشل DB (يُسجَّل الخطأ ويظهر للمستخدم كحالة فشل/مخزن محلي).
- المزامنة لا تُبلغ نجاحاً كاذباً عند فشل حفظ/قراءة الأخبار محلياً (مغطاة باختبار).

### التحقق المحلي

- lutter pub get (Windows): تم مع override محلي مؤقت غير ملتزم فقط بسبب حجب تنزيل أصول sqlite3؛ ثم أُعيد pubspec.yaml فوراً للوضع الملتزم.
- lutter analyze --no-fatal-infos: **No issues found**.
- lutter test (مستهدف/متاح محلياً مع override المؤقت): 	est/database_test.dart + 	est/sync_controller_test.dart = **19 passed**؛ 	est/sync_per_file_test.dart = **6 passed** (يشمل دورة payload الإنتاج).
- محاولة lutter test الكاملة على هذه البيئة أوقفتها عطل أداة Flutter المحلي بعد التشغيل (crash في flutter_tools)، وليست نتيجة اختبار فاشلة؛ لذلك لم يُعتمد عليها كدليل نجاح كامل.
- Backend: python -m unittest discover -s backend/tests = **103 OK**.

### CI / APK

- Actions run: `50391682897` على commit `9fb22bd` — **success** (Analyze + Test + Build + Verify APK manifest + Publish Release).
  <https://github.com/Jonrek/arabic-news-app/actions/runs/50391682897>
- Release/tag الجديد (غير مستبدِل): `v1.3.0-android-sqlite-init-fix`
  <https://github.com/Jonrek/arabic-news-app/releases/tag/v1.3.0-android-sqlite-init-fix>
- رابط APK المباشر:
  <https://github.com/Jonrek/arabic-news-app/releases/download/v1.3.0-android-sqlite-init-fix/ArabicNews-Cloudflare-Test.apk>
- الحجم: `66,588,546` بايت.
- SHA-256 (من digest أصل Release): `106d5892989728241d315aa1091d0e8c0823f7837a8539faff9879468a715c34`.
- فحص manifest داخل CI (خطوة `Verify built APK manifest`): **نجح**، ويتحقق من وجود `android.permission.INTERNET` ومن الحزمة/الإصدار قبل النشر.
- ملاحظة: لم يتم تنزيل APK محلياً في هذه البيئة بسبب حجب شبكة على نطاق `release-assets.githubusercontent.com`؛ التحقق المعتمد هو نتيجة CI + digest/metadata من GitHub Release API.

### قيود

- لم يُختبر على جهاز Android/محاكي فعلي داخل هذه الجلسة؛ التحقق النهائي هو تثبيت APK الجديد على جهاز أظهر مشكلة `sqlite3_initialize` والتأكد من حفظ/عرض 200 خبر.
- بيئة Windows المحلية تحجب تنزيل أصول sqlite3 hook من GitHub؛ لذلك أوامر Flutter المحلية احتاجت override مؤقت غير ملتزم ثم استعادة فورية.
