# BACKEND_CONTRACT — عقد البيانات الفعلي بين السحابة وتطبيق Flutter

> مصدر هذه الوثيقة: قراءة فعلية لملفات `public_data/*.json` ومقارنتها بـ
> `backend/validator.py` و`backend/common.py` و`backend/classifier.py` في المستودع.
> عند أي تعارض بين هذه الوثيقة وملف JSON حقيقي، **الملف الحقيقي هو المرجع**.

---

## 0. حقائق ثابتة

| البند | القيمة الفعلية |
|---|---|
| `schema_version` | `1` في كل الملفات الستة |
| عدد الأخبار | 200 (سقف الاحتفاظ) |
| عدد المنشورات | 51 (سقف 200) |
| حجم `latest.json` | ≈ 288 KB |
| حجم `social.json` | ≈ 55 KB |
| التصنيفات | 7 فقط، عربية، مطابقة حرفياً |
| أنواع المصادر | 4 فقط |
| كل التواريخ | ISO-8601 UTC تنتهي بـ `Z` |
| الترميز | UTF-8 بلا BOM |

### التصنيفات (ثابتة)

```
سياسة · اقتصاد · تقنية · محليات · رياضة · صحة · منوعات
```

### أنواع المصادر (ثابتة)

```
direct_rss · google_news_rss · fetchrss_facebook · telegram_public
```

`fetchrss_facebook` و`telegram_public` هما النوعان الاجتماعيان فقط، ولا يظهران في `latest.json`.

---

## 1. `latest.json` — الأخبار

```jsonc
{
  "schema_version": 1,
  "generated_at": "2026-11-29T10:31:42Z",
  "articles": [ Article, ... ]
}
```

### `Article`

| الحقل | النوع | إلزامي | ملاحظات |
|---|---|---|---|
| `id` | `String` | ✅ | SHA-256 hex (64 حرفاً)، فريد، ثابت |
| `title` | `String` | ✅ | غير فارغ، عربي |
| `content` | `String` | ✅ | **قد يكون `""`** — لا تفترض نصاً كاملاً |
| `url` | `String` | ✅ | http/https، رابط المصدر الأصلي |
| `image_url` | `String?` | ✅ (قد يكون null) | null أو http/https. 116/200 لها صورة |
| `source_id` | `String` | ✅ | مثال: `aljazeera` |
| `source_name` | `String` | ✅ | اسم عربي للعرض |
| `source_type` | `String` | ✅ | `direct_rss` أو `google_news_rss` فقط |
| `published_at` | `String` | ✅ | ISO-8601 UTC بـ `Z` |
| `fetched_at` | `String` | ✅ | ISO-8601 UTC بـ `Z` |
| `category` | `String` | ✅ | واحدة من السبع |
| `importance_score` | `int` | ✅ | 1..10 |
| `summary_ar` | `String` | ✅ | سطر واحد، عربي، ≤ 240 حرفاً فعلياً (الحد الأقصى المقبول 400) |
| `classification_provider` | `String` | ✅ | `gemini` \| `groq` \| `openrouter` \| `local_fallback` |
| `classification_status` | `String` | ✅ | `classified` \| `fallback` |

**قواعد التحويل إلى Model:**
- `id` → مفتاح أساسي نصي.
- `content` فارغ → `''` وليس `null`.
- `image_url` → `null` يبقى `null`.
- التواريخ → `DateTime` بـ UTC؛ عند فشل التحليل: `published_at` يسقط إلى `fetched_at`، وإن فشل الاثنان يُستبعد الخبر (لا يُعرض بتاريخ كاذب).
- `importance_score` → `int` مقصوص بين 1 و10 دفاعياً.
- الترتيب القادم من السحابة: `published_at DESC` ثم `fetched_at DESC`.

---

## 2. `social.json` — منشورات المصادر العامة

```jsonc
{ "schema_version": 1, "generated_at": "...Z", "social": [ Post, ... ] }
```

### `Post`

| الحقل | النوع | إلزامي | ملاحظات |
|---|---|---|---|
| `id` | `String` | ✅ | SHA-256 hex |
| `title` | `String` | ✅ | قد يكون مقتطفاً من النص |
| `content` | `String` | ✅ | **قد يكون `""`** |
| `url` | `String` | ✅ | رابط المنشور الأصلي |
| `image_url` | `String?` | ✅ (قد يكون null) | الغالب `null` في تيليغرام |
| `source_id` | `String` | ✅ | مثال: `tg_alarabiya` |
| `source_name` | `String` | ✅ | عربي |
| `source_type` | `String` | ✅ | `fetchrss_facebook` \| `telegram_public` |
| `published_at` | `String` | ✅ | ISO-8601 UTC |
| `fetched_at` | `String` | ✅ | ISO-8601 UTC |

**لا** تحتوي على `category` ولا `importance_score` ولا `summary_ar` ولا `classification_*`.
أي محاولة لقراءتها = خطأ في العقد.

---

## 3. `meta.json` — إحصاءات آخر تشغيل

```jsonc
{
  "schema_version": 1,
  "last_updated_utc": "2026-11-29T10:31:42Z",
  "run_status": "success",            // success | partial_success | failed
  "total_articles": 200,
  "new_articles": 9,
  "classified_articles": 200,
  "fallback_articles": 0,
  "social_posts": 51,
  "successful_sources": 15,
  "failed_sources": 0,
  "ai_provider_usage": { "gemini": 200, "groq": 0, "openrouter": 0, "local_fallback": 0 }
}
```

كل الأعداد أعداد صحيحة ≥ 0. `ai_provider_usage` يحتوي المفاتيح الأربعة دائماً.
استخدام التطبيق: شارة «بيانات قديمة» عندما `run_status != success`، وعرض «آخر تحديث» من `last_updated_utc`.

---

## 4. `app_config.json` — الإعدادات البعيدة

```jsonc
{
  "schema_version": 1,
  "config_version": 1,
  "updated_at": "...Z",
  "refresh_interval_minutes": 30,      // 5..1440
  "min_importance_score": 2,           // 1..10  ← حد استبعاد «الأهم الآن»
  "features": {
    "social_feed": true,
    "bookmarks": true,
    "personalization": true,
    "priority_keywords": true
  },
  "categories": ["سياسة", "اقتصاد", "تقنية", "محليات", "رياضة", "صحة", "منوعات"],
  "announcements": { "enabled": false, "message_ar": "" }
}
```

- `features` كائن غير فارغ، كل قيمه `bool`. مفاتيح غير معروفة تُتجاهل (لا تأثير).
- `categories` تُستخدم لشريط التصنيفات. عند فشل الملف → القائمة الافتراضية المضمّنة (نفس السبع).
- `announcements.enabled == false` → لا شريط إعلان.
- `min_importance_score` هو المصدر الرسمي لحد الاستبعاد في تبويب «الأهم الآن». الافتراضي 2.0 عند غيابه أو فساده.

---

## 5. `ads_config.json` — الإعلانات (معطّلة)

```jsonc
{
  "schema_version": 1,
  "enabled": false,
  "provider": "none",
  "placements": {
    "home_feed": false,
    "article_between_items": false,
    "social_feed": false
  },
  "frequency": { "show_after_articles": 8 }
}
```

- `enabled == false` → **صفر عناصر** في الواجهة، لا مساحة فارغة ولا شارة «إعلان».
- `placements` تُقرأ كمفاتيح معروفة فقط؛ أي مفتاح آخر يُتجاهل.
- لا AdMob، لا شبكة إعلانات، لا جمع بيانات.

---

## 6. `sources_public.json` — المصادر العامة

```jsonc
{
  "schema_version": 1,
  "sources": [
    {
      "source_id": "aljazeera",
      "name": "الجزيرة",
      "type": "direct_rss",          // أحد الأنواع الأربعة
      "enabled": true,
      "url": "https://...",
      "region": "QA",                // اختياري
      "language": "ar"               // اختياري
    }
  ]
}
```

- 16 مصدراً حالياً: 15 مفعّلاً + `alarabiya` معطّل.
- لا يوجد حقل `note` أو أي حقل داخلي آخر. أي حقل إضافي يُتجاهل.
- `enabled` هنا يعكس حالة السحابة، وليس تفضيل المستخدم المحلي.
- إيقاف مصدر محلياً يخفي أخباره من العرض فقط، ولا يوقف GitHub Actions. يجب أن تقول الواجهة ذلك بوضوح.

---

## 7. معالجة الأخطاء

| الحالة | السلوك |
|---|---|
| HTTP غير 200 | فشل الملف فقط، لا فشل المزامنة كلها |
| JSON غير صالح | رفض الملف، الاحتفاظ بالنسخة المحلية السليمة |
| `schema_version != 1` | رفض الملف مع تسجيل السبب (لا كسر صامت) |
| حقل إلزامي ناقص في خبر | استبعاد الخبر وحده، لا الملف |
| `published_at` غير صالح | محاولة `fetched_at`، ثم استبعاد الخبر |
| `image_url` غير صالح | تحويله إلى `null`، الخبر يبقى |
| `category` غير معروفة | تُقبل لكن تُعرض كـ«منوعات» في الفلترة، ولا تُسقط الخبر |
| فشل كل الملفات | استخدام قاعدة Drift المحلية + حالة «غير متصل» |
| قاعدة محلية فارغة + لا شبكة | حالة خطأ مع زر إعادة المحاولة |

لا تُعرَض Stack Trace للمستخدم. التفاصيل في `debugPrint` فقط.

---

## 8. تحويل التواريخ

```dart
DateTime? parseUtc(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return null;
  return parsed.isUtc ? parsed : parsed.toUtc();
}
```

- التخزين في Drift: `INTEGER` = `millisecondsSinceEpoch` (UTC) لتسهيل الفهرسة والمقارنة.
- العرض: توقيت محلي للمستخدم عبر `intl`/`DateFormat` مع لاحقة نسبية («قبل 12 دقيقة»).

---

## 9. توافق إصدارات Schema

- `schemaVersion` الحالي = 1.
- التطبيق يقبل `1` فقط. أي قيمة أعلى → يُرفض الملف ويُستخدم المخزّن المحلي، مع تسجيل `unsupported schema_version`.
- أي قيمة أقل → تُعامَل كـ 1 (لا يوجد إصدار أقدم فعلياً).
- `app_config.config_version` يزداد عند تغيير الإعدادات فقط؛ يُستخدم للكشف عن تغيير حقيقي وتجنّب إعادة الكتابة.
- تغيير `schema_version` مستقبلاً يتطلب مراجعة `BACKEND_CONTRACT.md` و`fromJson` معاً قبل النشر.

---

## 10. مصدر البيانات أثناء التطوير

- لا يوجد نشر Cloudflare بعد.
- التطبيق يقرأ `NEWS_API_BASE_URL` من `--dart-define`.
- للاختبار المحلي: `app/tool/serve_public.py` يخدم `../public_data` **للقراءة فقط** مع رؤوس CORS.
- اختبارات الوحدة تستخدم Fixtures داخل `app/test/fixtures/` (نسخ ثابتة، لا قراءة من `public_data` وقت التشغيل).
