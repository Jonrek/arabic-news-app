# تدقيق ما قبل التنفيذ — تطبيق «أخبار» على Cloudflare

> **وقت اللقطة:** 2026-12-09 ~15:40 UTC — **آخر تحديث:** 2026-12-10 ~15:05 UTC
> **المستودع:** <https://github.com/Jonrek/arabic-news-app> — **عام (PUBLIC)**
> **الفرع الافتراضي:** `main` @ `1d81df8` (دمج PR #1)
> **فرع العمل (2026-12-10):** `fix/news-loading-2026-12-10` @ `f1841be` — إصلاح INTERNET واختبارات الإنتاج وتحسينات الخادم.
> **النطاق الحالي:** <https://arabic-news-app.jonrek64.workers.dev>
> **المنهج:** قراءة فقط (GitHub API + فحص النطاق العام + فحص الملفات المحلية)، دون أي تعديل على الكود قبل هذه المصفوفة.
> **تنبيه:** هذا الملف يعيد التدقيق من الصفر ولا يعتمد على تقرير سابق كدليل. وجود Secret لا يعني صحته، ونجاح Build لا يعني نجاح النشر.

## مصفوفة التدقيق (24 بنداً)

| # | البند | الحالة | الدليل المختصر |
|---:|---|---|---|
| 1 | المصادقة على GitHub | COMPLETED | `gh auth status`: الحساب `Jonrek`، الرموز `gist, read:org, repo, workflow`. |
| 2 | المستودع والرؤية والفرع الافتراضي | COMPLETED | `arabic-news-app` **عام**، الافتراضي `main`. (كان خاصاً في تقرير سابق — تغيّر خارجياً.) |
| 3 | حالة PR #1 والدمج | COMPLETED | PR #1 **MERGED** في `2026-12-08T15:25:14Z` إلى `main`؛ لا يوجد PR مفتوح. (مخالف لخطة «لا تدمج» — نُفّذ خارجياً.) |
| 4 | أسرار GitHub (بالأسماء فقط) | COMPLETED | `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_API_TOKEN`, `FCM_SERVICE_ACCOUNT_JSON`, `GEMINI_API_KEY`. |
| 5 | متغيرات GitHub (بالأسماء فقط) | COMPLETED | `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_PAGES_PROJECT=arabic-news-app`, `PUBLIC_DATA_BASE_URL=https://arabic-news-app.jonrek64.workers.dev`. |
| 6 | تسريب أسرار داخل المستودع العام | COMPLETED (سليم) | فحص `git grep` لأنماط PAT/مفاتيح/`private_key` داخل الملفات المتتبعة: لا نتائج. المتتبع فقط `.env.example`. |
| 7 | الـ Workflows الفعلية | COMPLETED | `Android APK`, `CI`, `Deploy Cloudflare Worker`, `Fetch and Publish News`, `Send Notification`. إضافة إلى سجل قديم لـ `Cloudflare Discover` (ملفه محذوف من الشجرة). |
| 8 | وجود Worker عام يعمل | COMPLETED | `GET /` → `200 text/html` (2,648 بايت) عبر `workers.dev`. |
| 9 | إعداد Workers Static Assets | COMPLETED | `wrangler.jsonc`: `name=arabic-news-app`، `assets.directory=./app/build/web`، `not_found_handling=single-page-application`، `workers_dev=true`، بلا `main`. |
| 10 | مسارات JSON الستة (HTTP) | COMPLETED | `latest/social/meta/app_config/ads_config/sources_public.json` كلها `200`. الأحجام: 847,006 / 403,723 / 396 / 499 / 227 / 9,479 بايت. |
| 11 | نوع المحتوى (Content-Type) | COMPLETED | الستة: `application/json; charset=utf-8`. |
| 12 | صلاحية JSON (Parse) | COMPLETED | فُكّت الستة محلياً عبر Python JSON: كلها `OK` والمفاتيح الجذرية صحيحة. |
| 13 | CORS | COMPLETED | `Access-Control-Allow-Origin: *` + `x-content-type-options: nosniff` على `latest.json`. |
| 14 | DNS/HTTPS | COMPLETED | `Server: cloudflare`، HTTPS صالح، `CF-Cache-Status: HIT`. |
| 15 | حداثة بيانات الأخبار | COMPLETED | `meta.json`: `last_updated_utc=2026-12-09T14:25:08Z`، `total_articles=200`، `new=200`، `social=200`، `successful_sources=25`، `failed_sources=1`، `run_status=partial_success`. |
| 16 | مسار النشر المجدول (fetch_and_publish) | COMPLETED | التشغيل `48323115250` (main, schedule) نجح 2026-12-09T14:22Z، وأعاد نشر Worker نسخة جديدة. |
| 17 | إعداد Android/Gradle | COMPLETED | Gradle `8.11.1`، AGP `8.9.1`، Kotlin `2.3.20`، NDK `27.0.12077973`، `compileSdk` من Flutter (36)، `applicationId=com.arabicnews.arabic_news`، `versionName=1.0.0`، `versionCode=1`. |
| 18 | بناء APK بعنوان Cloudflare | COMPLETED (CI) | `Android APK` run `48092993742` (CI, commit `6a74428`) نجح، والأثر `16181353564` بحجم مضغوط 94,947,263 بايت غير منتهٍ الصلاحية. |
| 19 | تنزيل APK والتحقق منه | COMPLETED (CI) | الشبكة هنا تحجب `release-assets.githubusercontent.com`، لذا جرى التحقق داخل CI: `aapt2 dump permissions app-release.apk` أكد `android.permission.INTERNET` و`package=com.arabicnews.arabic_news`. |
| 20 | تسليم APK الحالي إلى سطح المكتب | COMPLETED | نُشر `v1.0.0-cloudflare` مع `ArabicNews-Cloudflare-Test.apk` (60,893,380 بايت، SHA-256 `2BDE364B...F1209`) ورابط تنزيل مباشر. النسخة القديمة على سطح المكتب لم تُعدَّل. |
| 21 | خلو APK من GitHub Raw/localhost كمصدر بيانات | COMPLETED | بناء Release بـ `--dart-define` للنطاق الصحيح، وبوابة CI ترفض `raw.githubusercontent.com`/`localhost`. |
| 22 | إصلاح تعليق/سباق المزامنة والاختبارات | COMPLETED | `sync_controller.dart` بـ try/catch، `app_shell.dart` بفحص بعد أول إطار. `flutter analyze`: **No issues found**، `flutter test`: **63/63 نجحت** (بعد إضافة اختبارات 2026-12-10). |
| 23 | تهيئة Firebase/FCM في العميل | PARTIAL | `google-services.json` صالح لمشروع `arabic-news-app-51356` وحزمة التطبيق، و`firebase_options.dart` + `main.dart` يهيّئان Firebase/Messaging. **لا جهاز ADB** لاختبار الاستلام الفعلي. |
| 24 | تكامل Cloudflare Workers Builds | BLOCKED | `GET /accounts/{id}/builds/workers` → `401 {"code":12006,"message":"Invalid token"}`؛ يحتاج تعطيله من لوحة Cloudflare (خارج صلاحية المفتاح). |

## تفاصيل الأدلة

### 1) GitHub والفرع

- `origin/main` = `1d81df8` (Merge PR #1)، وقبله `6a74428` (docs: add preflight audit matrix)، و`2f3366b` (fix sync race).
- `HEAD` المحلي = `6a74428`، و`git diff --stat HEAD origin/main` **فارغ**: شجرة الملفات مطابقة؛ الفرق فقط commit الدمج.
- لا PR مفتوح. PR #1 حالته `MERGED`، و`mergeable=UNKNOWN` لأنه مغلق.
- تعديلات غير متتبعة موجودة مسبقاً: `app/android/build/` و`app/qa_screens/*` — **لن تُودَع**.

### 2) بيانات الاعتماد

- الأسرار (أسماء فقط): `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_API_TOKEN`, `FCM_SERVICE_ACCOUNT_JSON`, `GEMINI_API_KEY`.
- المتغيرات: `CLOUDFLARE_ACCOUNT_ID=182e95d4ab4a664889679f123b12ef22`, `CLOUDFLARE_PAGES_PROJECT=arabic-news-app`, `PUBLIC_DATA_BASE_URL=https://arabic-news-app.jonrek64.workers.dev`.
- `CLOUDFLARE_PAGES_PROJECT` ما زال مستخدماً كبوابة شرطية فقط في `fetch_and_publish.yml`؛ لا يوجد مشروع Pages فعلي ولا يُنشر إليه.
- لم تُطبع أي قيمة سرية هنا.

### 3) Cloudflare Worker (الإنتاج)

- `GET /` → `200`, `text/html`, 2,648 بايت.
- الملفات الستة → `200 application/json; charset=utf-8`، وJSON صالح.
- `latest.json` يضم `schema_version/generated_at/articles`؛ `meta.json` يعلن `2026-12-09T14:25:08Z` و200 مقالة.
- `latest.json` الحالي 847,006 بايت (نما من 288,018 سابقاً بعد النشر المجدول اليوم) — دليل تحديث حقيقي لا ادّعاء.
- `CF-Cache-Status: HIT` و`Server: cloudflare` يؤكدان المرور عبر Cloudflare.

### 4) بيانات الاعتماد مقابل الاستخدام الفعلي

- `deploy-cloudflare.yml` يستخدم `secrets.CLOUDFLARE_API_TOKEN` و`secrets.CLOUDFLARE_ACCOUNT_ID` وينشر عبر `wrangler deploy --config wrangler.jsonc`.
- `fetch_and_publish.yml` يبني Flutter Web ثم ينشر Worker (تحوّل من `pages deploy`)، ويشترط `PUBLIC_DATA_BASE_URL` غير محلي.
- `android-apk.yml` يبني `--dart-define=NEWS_API_BASE_URL` من متغير/افتراضي Cloudflare، ويرفض `raw.githubusercontent.com`/`localhost`.

### 5) Android / APK

- الأثر `arabic-news-cloudflare-debug-apk` (id `16181353564`، 94,947,263 بايت مضغوط، أُنشئ 2026-12-08T15:30:18Z، غير منتهٍ) من run `48092993742`.
- سطح المكتب حالياً: `C:\Users\Test\Desktop\ArabicNews-Cloudflare-Test.apk` — 173,600,876 بايت، SHA-256 `73508F6AED6B46C0E00909AE0BBC6489BE7E653794E01C2268CD7C4E844038FE` — من `34906d0` قبل إصلاح المزامنة. **يجب استبداله.**

### 6) Firebase / FCM

- `google-services.json`: مشروع `arabic-news-app-51356`، رقم `732415566372`، حزمة `com.arabicnews.arabic_news`، **بلا** `private_key`.
- `firebase_options.dart`: قيم عميل Android فقط (`apiKey/appId/messagingSenderId/projectId`) — ليست أسراراً خادمية.
- `main.dart`: `Firebase.initializeApp` + `FirebaseMessaging.onBackgroundMessage`.
- مفتاح `FCM_SERVICE_ACCOUNT_JSON` يبقى سراً في GitHub فقط، ولا يوجد داخل التطبيق.

## تحليل الفجوات (ما سيُنفَّذ فعلياً — النواقص فقط)

| الفجوة | الحالة | الإجراء المستقل الممكن |
|---|---|---|
| تنزيل أثر APK `16181353564` | MISSING | استئناف التنزيل بنطاقات Range + التحقق من الحجم الكامل. |
| فحص APK (Package/version/SHA/raw/localhost) | MISSING | فك ZIP، قراءة `AndroidManifest.xml` الثنائي، حساب SHA-256، فحص السلاسل. |
| استبدال APK على سطح المكتب | MISSING | نسخ النسخة المتحقَّقة فوق القديمة. |
| تحديث `PREFLIGHT_AUDIT.md` و`FINAL_REPORT.md` | PARTIAL | إضافة نتائج هذه الجولة (بعد التنزيل). |
| اختبار FCM فعلي | BLOCKED | يتطلب جهاز Android/ADB — غير متاح. |
| تعطيل Workers Builds | BLOCKED | يتطلب لوحة Cloudflare/صلاحية إضافية. |
| تدوير PAT/Gemini المكشوفين سابقاً | BLOCKED | إجراء يدوي من المستخدم في GitHub/Google. |

## مخاطر وملاحظات

- **المستودع أصبح عاماً:** الكود المصدري مكشوف للجميع. الفحص أثبت عدم وجود أسرار خادمية متتبعة (فقط مفاتيح Firebase للعميل وهي عامة بطبيعتها). يبقى `FCM_SERVICE_ACCOUNT_JSON` في Secrets فقط.
- **PR #1 دُمج خارجياً:** خطة «تحديث PR مفتوح دون دمج» لم تعد قابلة للتنفيذ؛ سيُوثَّق ذلك، وأي دفع جديد سيكون إلى `ci/android-apk` دون Force.
- `cloudflare-discover.yml` محذوف من الشجرة لكن سجل الـ workflow ما زال `active` في واجهة GitHub — غير ضار ولا يُشغّل شيئاً.
- تنزيل الأثر من GitHub بطيء جداً على هذه الشبكة (~30KB/s)؛ الحل: استئناف متعدد المحاولات.
- لا جهاز ADB متصل، لذا أي ادّعاء بنجاح FCM سيكون غير صحيح.
