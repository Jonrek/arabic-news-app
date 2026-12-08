# تدقيق ما قبل التنفيذ — تطبيق «أخبار» على Cloudflare

> **وقت اللقطة:** 2026-12-08 ~15:05 UTC
> **المستودع:** <https://github.com/Jonrek/arabic-news-app> (عام)
> **الفرع المحلي:** `ci/android-apk` @ `194b9f4` (متزامن مع `origin/ci/android-apk`)
> **الفرع الافتراضي:** `main` @ `4e9ddf3`
> **النطاق الحالي:** <https://arabic-news-app.jonrek64.workers.dev>
> **المنهج:** قراءة فقط أولاً (GitHub API + فحص النطاق العام + الملفات المحلية)، دون تعديل أي شيء قبل هذه المصفوفة.

## حالات التدقيق (15 بنداً)

| # | البند | الحالة | الدليل المختصر |
|---:|---|---|---|
| 1 | المستودع والفرع وحالة PR #1 | COMPLETED | PR #1 مفتوح، `mergeable=MERGEABLE`، لكن `mergeStateStatus=UNSTABLE` بسبب فحص Cloudflare فقط. |
| 2 | أسرار GitHub المطلوبة | COMPLETED | `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_API_TOKEN`, `FCM_SERVICE_ACCOUNT_JSON`, `GEMINI_API_KEY` موجودة (لن تُطبع قيمها). |
| 3 | متغيرات GitHub المطلوبة | COMPLETED | `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_PAGES_PROJECT=arabic-news-app`, `PUBLIC_DATA_BASE_URL=https://arabic-news-app.jonrek64.workers.dev`. |
| 4 | وجود Worker عام يعمل | COMPLETED | `GET /` يعيد `200` و HTML لواجهة Flutter عبر `workers.dev`. |
| 5 | أصول Flutter Web + SPA fallback على Worker | COMPLETED | `wrangler.jsonc` يشير إلى `./app/build/web` مع `not_found_handling: single-page-application`، والنشر الأخير ناجح (run `48087876271`). |
| 6 | مسارات JSON الستة + CORS | COMPLETED | `latest/social/meta/app_config/ads_config/sources_public.json` كلها `200 application/json; charset=utf-8` و JSON صالح و `Access-Control-Allow-Origin: *`. |
| 7 | حداثة بيانات الأخبار (النشر الدوري) | PARTIAL | Worker يخدم بيانات قديمة: `last_updated_utc=2026-11-29T10:31:42Z`، وكل تشغيلات `fetch_and_publish` المجدولة على `main` فاشلة (آخرها `47989247363`). |
| 8 | إعداد Android/Gradle | COMPLETED | Gradle 8.11.1 / AGP 8.9.1 / Kotlin 2.3.20 / NDK 27.0.12077973، وبناء APK في CI ناجح. |
| 9 | بناء APK بعنوان الإنتاج | COMPLETED | Run `47216473537` (من `34906d0`) بنى APK بـ `NEWS_API_BASE_URL=https://arabic-news-app.jonrek64.workers.dev`. |
| 10 | التحقق من APK الناتج (حزمة/إصدار/حجم/بصمة/أسرار) | PARTIAL | الأثر `arabic-news-cloudflare-debug-apk` بحجم 94,939,319 بايت موجود، لكن لم يُنزَّل ويُفحص بعد. |
| 11 | تهيئة Firebase/FCM في العميل | PARTIAL | `google-services.json` متتبع وصالح لحزمة `com.arabicnews.arabic_news`، ولا مفاتيح service account داخل التطبيق؛ لا يوجد جهاز لاختبار FCM فعلي. |
| 12 | إصلاح تعليق المزامنة + اختبار انحدار | COMPLETED | `sync_controller.dart` يعالج المهلة، واختبار `http_timeout_test.dart` موجود ضمن 59 اختباراً ناجحاً. |
| 13 | فحوص CI على الفرع | COMPLETED | `CI` run `48087887530` ناجح، `Deploy Cloudflare Worker` run `48087876271` ناجح، `Android APK` run `47216473537` ناجح. |
| 14 | تعارض تكامل Cloudflare Workers Builds | BLOCKED | فحص GitHub `Workers Builds: arabic-news-app` يفشل دائماً؛ `GET /builds/workers` يعيد `401 {"code":12006,"message":"Invalid token"}`؛ يحتاج لوحة Cloudflare لتعطيل التكامل. |
| 15 | تسليم APK إلى سطح المكتب | MISSING | لا يوجد `ArabicNews-Cloudflare-Test.apk` على سطح المكتب؛ الموجود `ArabicNews-Test.apk` قديم (173.6MB) مبني على GitHub Raw وغير صالح للإنتاج. |

## تفاصيل الأدلة

### 1) GitHub

- المستخدم المصادق: `Jonrek`.
- `origin/main` = `4e9ddf3`، وفرع العمل `ci/android-apk` = `194b9f4`.
- PR #1: «ci: add manual Android debug APK workflow»، `OPEN`، `MERGEABLE`، `UNSTABLE`.
- فحوص PR #1 وقت اللقطة:
  - `Flutter analyze & test` → SUCCESS
  - `Backend tests & data validation` → SUCCESS
  - `Build Flutter Web and deploy static assets` → SUCCESS
  - `Workers Builds: arabic-news-app` → FAILURE (تكامل Cloudflare، خارج المسار المعتمد)

### 2) بيانات الاعتماد والمتغيرات

- الأسرار: `CLOUDFLARE_ACCOUNT_ID`، `CLOUDFLARE_API_TOKEN`، `FCM_SERVICE_ACCOUNT_JSON`، `GEMINI_API_KEY`.
- المتغيرات: `CLOUDFLARE_ACCOUNT_ID=182e95d4ab4a664889679f123b12ef22`، `CLOUDFLARE_PAGES_PROJECT=arabic-news-app`، `PUBLIC_DATA_BASE_URL=https://arabic-news-app.jonrek64.workers.dev`.
- ملاحظة: `CLOUDFLARE_ACCOUNT_ID` موجود سراً ومتغيراً؛ سير العمل يقرأ السر.
- لا تُطبع أي قيمة سرية في هذا الملف أو في السجلات.

### 3) Cloudflare Worker

- `GET /` → `200`، HTML يحتوي `flutter_bootstrap.js`.
- `GET /latest.json` → `200`، `application/json; charset=utf-8`، `CF-Cache-Status: HIT`، `Access-Control-Allow-Origin: *`.
- `meta.json` الحالي:
  - `last_updated_utc`: `2026-11-29T10:31:42Z`
  - `total_articles`: 200، `social_posts`: 51
  - `successful_sources`: 15، `failed_sources`: 0
  - `ai_provider_usage`: `{"gemini":200,"groq":0,"openrouter":0,"local_fallback":0}`
- سبب التقادم: نسخة `main` من `fetch_and_publish.yml` ما زالت تنفّذ `wrangler pages deploy` على مشروع Pages غير موجود، فتفشل كل التشغيلات المجدولة. إصلاحها (التحويل إلى `wrangler deploy`) موجود على فرع `ci/android-apk` فقط.

### 4) Android / APK

- أثر APK: `arabic-news-cloudflare-debug-apk` — 94,939,319 بايت — من run `47216473537` / commit `34906d0`.
- الالتزام `34906d0` يضبط `NEWS_API_BASE_URL` على نطاق Worker عند البناء.
- أثر قديم على سطح المكتب: `C:\Users\Test\Desktop\ArabicNews-Test.apk` — 173,600,628 بايت — مبني على GitHub Raw (غير صالح).
- يوجد تعديل محلي غير مُودَع على `app/lib/shared/presentation/app_shell.dart` يضيف `fireImmediately: true` لضمان بدء المزامنة الأولى؛ لم يُبنَ به APK بعد.

### 5) Firebase / FCM

- `app/android/app/google-services.json` متتبع، الحزمة `com.arabicnews.arabic_news`، المشروع `arabic-news-app-51356`، بلا مفاتيح إدارية.
- `AndroidManifest.xml` يضم `POST_NOTIFICATIONS` والقناة `news_default`.
- لا جهاز Android متصل، لذا اختبار الاستلام الفعلي غير ممكن في هذه الجولة.

## ما سيُنفَّذ (الفجوات فقط)

1. التحقق من تعديل `app_shell.dart` (تنسيق/تحليل/اختبار) ثم إيداعه ودفعه.
2. إعادة بناء APK من رأس الفرع الحالي عبر `Android APK` بعنوان Worker، ثم تنزيله والتحقق من الحزمة/الإصدار/الحجم/SHA-256/عدم وجود أسرار، وتسليمه إلى سطح المكتب.
3. دمج PR #1 في `main` (بدون force) لتشغيل نسخة `fetch_and_publish` المُصلحة.
4. تشغيل `Fetch and Publish News` يدوياً على `main` والتحقق من `meta.json` جديد (تاريخ حديث + عدّادات AI).
5. إعادة فحص الجذر ومسارات JSON الستة وCORS بعد النشر.
6. تشغيل `flutter analyze` / `flutter test` / اختبارات الخلفية وتوثيق النتائج.
7. تحديث `PREFLIGHT_AUDIT.md` و`FINAL_REPORT.md`، ثم دفع توثيق نهائي دون تضمين مخرجات البناء أو صور QA.

## مخاطر وقيود معروفة

- تكامل Cloudflare Workers Builds على GitHub لا يمكن تعطيله أو فحصه بالمفتاح الحالي (BLOCKED؛ يحتاج لوحة Cloudflare).
- `fetch_and_publish` (كل 30 دقيقة) و`deploy-cloudflare` (عند الدفع) ينشران نفس Worker بمجموعتي تزامن مختلفتين؛ احتمال تسابق غير مثبت الضرر.
- مفتاح Gemini في `.env` المحلي بصيغة غير معتادة ويحتاج تدويراً؛ لن يُستخدم محلياً في هذه الجولة، وسيُعتمد على سر CI.
- GitHub Raw غير قابل للوصول من هذا الجهاز، ما يؤكد عدم صلاحية APK القديم.
