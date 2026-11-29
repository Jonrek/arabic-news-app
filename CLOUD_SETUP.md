# دليل التشغيل السحابي — تطبيق الأخبار العربي الذكي

هذا الدليل يشرح بناء وتشغيل الجزء السحابي بالكامل: جمع الأخبار، تصنيفها بالذكاء الاصطناعي،
توليد ملفات JSON، نشرها على Cloudflare Pages، وتشغيلها دورياً عبر GitHub Actions.

> **نطاق المشروع:** هذا الجزء مسؤول عن السحابة فقط. تطبيق Flutter يُبنى لاحقاً ويستهلك ملفات JSON.
> لا تضع أي مفتاح API داخل ملفات `public_data/` أو داخل تطبيق Flutter.

---

## 1) المعمارية

```
مصادر الأخبار (RSS / Google News / FetchRSS / Telegram)
        ↓
collector.py  (جلب + توحيد + إزالة تكرار + دمج مع النسخة السابقة)
        ↓
.work/collected.json  (حالة وسيطة غير منشورة)
        ↓
classifier.py  (Gemini → Groq → OpenRouter → مصنف محلي)
        ↓
public_data/*.json  (توليد + تحقق صارم)
        ↓
Cloudflare Pages
        ↓
تطبيق Flutter (لاحقاً)
```

### المبادئ الأساسية

- عزل فشل كل مصدر: فشل مصدر واحد لا يوقف البقية.
- لا تُفقد الأخبار المصنفة سابقاً بسبب فشل تشغيل واحد.
- لا تُعاد تصنيف الأخبار القديمة.
- لا يُنشر JSON غير صالح.
- كل التواريخ بتوقيت UTC بصيغة ISO 8601.
- التشغيل قابل للتكرار دون إحداث تكرارات.

---

## 2) المتطلبات

| المتطلب | الإصدار |
|---|---|
| Python | 3.11 أو أحدث (تم الاختبار على 3.14) |
| Git | أي إصدار حديث |
| حساب GitHub | لـ Actions |
| حساب Cloudflare | مجاني، مع Pages |
| Node.js | مطلوب فقط لتشغيل Wrangler محلياً (اختياري) |

المفاتيح التالية **اختيارية** للتشغيل المحلي؛ النظام يعمل بدونها عبر المصنف المحلي:

- `GEMINI_API_KEY` (المزود الأساسي)
- `GROQ_API_KEY` (الاحتياطي الثاني)
- `OPENROUTER_API_KEY` (الاحتياطي الثالث)

---

## 3) التثبيت المحلي

### 3.1 إنشاء بيئة افتراضية

```bash
python -m venv .venv
# Windows
.venv\Scripts\activate
# Linux/macOS
source .venv/bin/activate
```

### 3.2 تثبيت الحزم

```bash
python -m pip install --upgrade pip
python -m pip install -r backend/requirements.txt
```

الحزم المستخدمة:

| الحزمة | الغرض |
|---|---|
| `feedparser==6.0.14` | قراءة RSS/Atom |
| `googlenewsdecoder==0.2.2` | فك روابط Google News |
| `beautifulsoup4` | تنظيف HTML وتحليل Telegram |
| `requests` | طلبات HTTP |

### 3.3 إعداد الأسرار محلياً

انسخ `.env.example` إلى `.env` واملأ ما تحتاجه. ملف `.env` مستثنى من Git.

```bash
cp .env.example .env
```

### 3.4 تشغيل كل الاختبارات

```bash
bash backend_tests_run.sh
```

أو يدوياً:

```bash
python -m compileall -q backend
python -m unittest discover -s backend/tests -v
python backend/validator.py public_data
```

---

## 4) هيكل المشروع

```
backend/
  collector.py        نقطة دخول الجمع
  classifier.py       نقطة دخول التصنيف + توليد JSON
  publisher.py        كتابة الملفات ذرّياً
  validator.py        التحقق من المخططات
  common.py           أدوات مشتركة (تطبيع، بصمات، تواريخ)
  sources.json        إعداد المصادر
  requirements.txt
  tests/
    fixtures/         بيانات اختبارية (ليست أخباراً حقيقية)
.github/workflows/
  fetch_and_publish.yml
public_data/          ملفات النشر (جذر موقع Cloudflare Pages)
.work/                حالة وسيطة (مستثناة من Git)
.env.example
.gitignore
CLOUD_SETUP.md
backend_tests_run.sh
```

---

## 5) إعداد المصادر — `backend/sources.json`

### 5.1 الأنواع الأربعة المدعومة

| النوع | الوصف |
|---|---|
| `direct_rss` | خلاصة RSS/Atom مباشرة من الناشر |
| `google_news_rss` | خلاصة بحث Google News (تُفك روابطها لاحقاً) |
| `fetchrss_facebook` | خلاصة FetchRSS لصفحة Facebook عامة (حد أقصى 5) |
| `telegram_public` | قناة Telegram عامة عبر `https://t.me/s/<channel>` |

### 5.2 الشكل العام

```json
{
  "schema_version": 1,
  "retention": {
    "latest_limit": 200,
    "social_limit": 200,
    "retention_days": 60
  },
  "sources": [
    {
      "id": "aljazeera",
      "name": "الجزيرة",
      "type": "direct_rss",
      "url": "https://www.aljazeera.net/aljazeerarss/...",
      "enabled": true,
      "region": "QA",
      "language": "ar"
    }
  ]
}
```

قواعد التحقق الآلي:

- `type` يجب أن يكون أحد الأنواع الأربعة فقط.
- `id` فريد ولا يتكرر.
- الروابط يجب أن تكون `http` أو `https` صالحة.
- `fetchrss_facebook` المفعّلة لا تتجاوز 5.
- `google_news_rss` تتطلب `query` و`hl` و`gl` و`ceid`.

### 5.3 إضافة مصدر RSS

أضف عنصراً:

```json
{
  "id": "my_source",
  "name": "اسم المصدر",
  "type": "direct_rss",
  "url": "https://example.com/rss.xml",
  "enabled": true,
  "region": "SA",
  "language": "ar"
}
```

> **قاعدة إلزامية:** لا تخترع رابطاً. افتحه في المتصفح أولاً وتأكد أنه يعيد XML/RSS صالحاً.
> إن لم تتأكد، ضعه `"enabled": false` ووثّق السبب في `note`.

### 5.4 إضافة قناة Telegram عامة

```json
{
  "id": "tg_mychannel",
  "name": "اسم القناة",
  "type": "telegram_public",
  "channel": "mychannel",
  "enabled": true,
  "region": "SY",
  "language": "ar"
}
```

الشروط:

- القناة عامة ومعاينتها مفعّلة: `https://t.me/s/mychannel` يجب أن تُظهر منشورات.
- لا يستخدم النظام Telegram Bot API ولا Token.
- المنشورات بلا نص تُتجاهل بأمان، والمنشورات المثبتة (service messages) تُتجاهل.
- رابط المنشور يُبنى بالشكل `https://t.me/<channel>/<post_id>`.

### 5.5 FetchRSS لصفحات Facebook العامة

```json
{
  "id": "fetchrss_page",
  "name": "اسم الصفحة",
  "type": "fetchrss_facebook",
  "url": "https://fetchrss.com/feed/XXXX.rss",
  "enabled": true,
  "region": "SY"
}
```

- الحد الأقصى 5 روابط مفعّلة.
- لا يحاول النظام تجاوز تسجيل الدخول أو الحماية.
- خلاصة فارغة تُعدّ نجاحاً بصفر عناصر، ولا تمسح المنشورات السابقة.

### 5.6 Google News

```json
{
  "id": "gnews_alarabiya",
  "name": "العربية (عبر Google News)",
  "type": "google_news_rss",
  "query": "site:alarabiya.net",
  "hl": "ar",
  "gl": "SA",
  "ceid": "SA:ar",
  "enabled": true
}
```

يبني النظام الرابط تلقائياً:

```
https://news.google.com/rss/search?q=<query>&hl=ar&gl=SA&ceid=SA:ar
```

ثم يحاول فك الروابط عبر `googlenewsdecoder`. عند الفشل يُحتفظ برابط Google الأصلي ويُسجَّل الفشل.
عدد عمليات الفك محدود لكل تشغيل (`MAX_GOOGLE_DECODE_PER_RUN`، افتراضياً 30) لتجنّب بطء التشغيل.

### 5.7 حالة المصادر الحالية

| المصدر | الحالة |
|---|---|
| الجزيرة، فرانس 24، الشرق الأوسط، المصري اليوم، BBC عربي، سكاي نيوز عربية، RT عربي | مفعّلة ومتحقق منها |
| العربية (RSS مباشر) | **معطّلة**: الخلاصة تغلق الاتصال من بيئات الاستضافة. معوّضة عبر `gnews_alarabiya` |
| Google News: `site:alarabiya.net` و`سوريا` | مفعّلة |
| FetchRSS (وزارة التنمية الإدارية) | مفعّلة، لكن الخلاصة فارغة حالياً |
| Telegram: الإخبارية السورية، تكناوي، الفنون، اقتصاد، العربية | مفعّلة |
| تكناوي (`technawidotnet`) | آخر منشوراتها قديمة؛ أثرها محدود |

---

## 6) مفاتيح الذكاء الاصطناعي

### 6.1 Gemini (المزود الأساسي)

1. افتح <https://aistudio.google.com/app/apikey>.
2. أنشئ مفتاح API جديداً.
3. ضعه في `GEMINI_API_KEY`.
4. النموذج الافتراضي: `gemini-3.5-flash-lite` (قابل للتغيير عبر `GEMINI_MODEL`).

يستخدم النظام `responseMimeType=application/json` مع `responseSchema` لضمان مخرجات منظمة.

### 6.2 Groq (الاحتياطي الثاني)

1. افتح <https://console.groq.com/keys>.
2. أنشئ مفتاحاً.
3. ضعه في `GROQ_API_KEY`.
4. النموذج الافتراضي: `openai/gpt-oss-20b` (عبر `GROQ_MODEL`).

> لا يُستخدم `llama-3.1-8b-instant` لأنه لم يعد مناسباً للاعتماد عليه.

### 6.3 OpenRouter (الاحتياطي الثالث)

1. افتح <https://openrouter.ai/keys>.
2. أنشئ مفتاحاً.
3. ضعه في `OPENROUTER_API_KEY`.
4. النموذج الافتراضي: `google/gemma-4-31b-it:free` (عبر `OPENROUTER_MODEL`).

### 6.4 ترتيب الاستدعاء

```
Gemini → Groq → OpenRouter → المصنف المحلي
```

- فشل مزود لا يوقف بقية الأخبار.
- عند `429`: Backoff + احترام `Retry-After` + تخفيض حجم الدفعة من 30 إلى 15.
- عند `403/400/404`: تسجيل السبب والانتقال للمزود التالي دون حلقات تكرار.
- عند فشل الجميع: يعمل المصنف المحلي ويعلّم الخبر بـ `classification_provider: local_fallback`.

---

## 7) GitHub Secrets

اذهب إلى: `Settings → Secrets and variables → Actions → Secrets`

| الاسم | إلزامي؟ | الوصف |
|---|---|---|
| `GEMINI_API_KEY` | لا | المزود الأساسي |
| `GROQ_API_KEY` | لا | الاحتياطي الثاني |
| `OPENROUTER_API_KEY` | لا | الاحتياطي الثالث |
| `CLOUDFLARE_API_TOKEN` | للنشر | توكن Cloudflare |
| `CLOUDFLARE_ACCOUNT_ID` | للنشر | معرف الحساب |

لا تكتب أي مفتاح داخل YAML أو Python أو `public_data/`.

---

## 8) GitHub Variables

اذهب إلى: `Settings → Secrets and variables → Actions → Variables`

| الاسم | مثال | الوصف |
|---|---|---|
| `CLOUDFLARE_PAGES_PROJECT` | `arabic-news` | اسم مشروع Pages |
| `PUBLIC_DATA_BASE_URL` | `https://arabic-news.pages.dev` | لتحميل النسخة السابقة |
| `GEMINI_MODEL` | `gemini-3.5-flash-lite` | اختياري |
| `GROQ_MODEL` | `openai/gpt-oss-20b` | اختياري |
| `OPENROUTER_MODEL` | `google/gemma-4-31b-it:free` | اختياري |

> **مهم:** `PUBLIC_DATA_BASE_URL` هو ما يمنع فقد الأخبار وإعادة تصنيفها.
> إن كان فارغاً، يقرأ النظام ملفات `public_data/` المحلية داخل المستودع (إن وُجدت).

---

## 9) إنشاء مشروع Cloudflare Pages

1. سجّل الدخول إلى <https://dash.cloudflare.com>.
2. اذهب إلى `Workers & Pages → Create → Pages`.
3. اختر `Direct Upload` (لأن النشر يتم من GitHub Actions وليس من ربط Git).
4. اسم المشروع، مثلاً: `arabic-news`.
5. احفظ الاسم في المتغير `CLOUDFLARE_PAGES_PROJECT`.

جذر النشر هو مجلد `public_data/`، لذلك ستكون الملفات متاحة مباشرة على:

```
https://<project>.pages.dev/latest.json
```

---

## 10) إنشاء Cloudflare API Token

1. `My Profile → API Tokens → Create Token`.
2. استخدم قالب `Custom token`.
3. الصلاحيات:
   - `Account → Cloudflare Pages → Edit`
4. الموارد: الحساب المحدد فقط.
5. أنشئ التوكن وانسخه فوراً إلى `CLOUDFLARE_API_TOKEN`.
6. `CLOUDFLARE_ACCOUNT_ID` موجود في صفحة الحساب (Account ID).

> استخدم أقل صلاحيات ممكنة. لا تمنح التوكن صلاحيات DNS أو Workers إن لم تكن مطلوبة.

---

## 11) النشر الأول

### الطريقة أ: محلياً

```bash
python backend/collector.py
python backend/classifier.py
python backend/validator.py public_data
npx --yes wrangler@4.169.1 pages deploy public_data --project-name arabic-news --branch main
```

### الطريقة ب: عبر GitHub Actions

1. ارفع المشروع إلى GitHub.
2. أضف Secrets وVariables.
3. شغّل الـ Workflow يدوياً (انظر القسم 12).
4. بعد نجاح النشر، اضبط `PUBLIC_DATA_BASE_URL` على رابط المشروع.

> في أول تشغيل إذا كانت الملفات غير موجودة (404) يبدأ النظام من الصفر ويسجّل ذلك.
> إذا كانت الملفات موجودة لكن فشل تحميلها، يتوقف التشغيل ولا ينشر نسخة ناقصة.

---

## 12) تشغيل الـ Workflow يدوياً

1. `Actions → Fetch and Publish News`.
2. `Run workflow → Run workflow`.
3. راقب الخطوات:
   - `Run unit tests`
   - `Collect news`
   - `Classify and generate JSON`
   - `Validate published JSON`
   - `Deploy to Cloudflare Pages`

الجدولة تعمل كل 30 دقيقة عبر:

```yaml
schedule:
  - cron: "*/30 * * * *"
```

> GitHub لا يضمن دقة التوقيت، وقد يؤخر التشغيل عند الضغط.
> كما قد تُعطَّل الجدولة تلقائياً بعد 60 يوماً من عدم النشاط في المستودع العام؛
> لذلك أبقِ `workflow_dispatch` متاحاً وشغّله يدوياً عند الحاجة.

---

## 13) قراءة `meta.json`

```json
{
  "schema_version": 1,
  "last_updated_utc": "2026-11-29T10:21:15Z",
  "run_status": "success",
  "total_articles": 200,
  "new_articles": 12,
  "classified_articles": 10,
  "fallback_articles": 2,
  "social_posts": 35,
  "successful_sources": 15,
  "failed_sources": 1,
  "ai_provider_usage": {
    "gemini": 8,
    "groq": 2,
    "openrouter": 0,
    "local_fallback": 2
  }
}
```

| الحقل | المعنى |
|---|---|
| `run_status` | `success` أو `partial_success` (وجود مصادر فاشلة) |
| `new_articles` | عدد الأخبار الجديدة في هذا التشغيل |
| `fallback_articles` | عدد الأخبار التي صنّفها المصنف المحلي |
| `successful_sources` / `failed_sources` | حالة المصادر |
| `ai_provider_usage` | توزيع التصنيف على المزودين |

---

## 14) معالجة أخطاء النشر

| المشكلة | الحل |
|---|---|
| فشل `googlenewsdecoder` | تأكد من الإصدار `0.2.2` وPython ≥ 3.11، وابقِ الاستدعاء داخل try/except |
| Gemini 429 | Backoff + Retry-After + دفعات 15 + الانتقال لـ Groq |
| Gemini 403 | تحقق من المفتاح والمشروع والقيود الإقليمية |
| فشل Groq | تحقق من اسم النموذج والمفتاح |
| فشل OpenRouter | تحقق من توفر النموذج المجاني |
| فشل كل مزودي AI | يعمل المصنف المحلي تلقائياً |
| FetchRSS متوقف | يبقى العنصر السابق منشوراً، ويُسجَّل فشل المصدر |
| تغيّر HTML في Telegram | المحلل يستخدم أكثر من selector، ويفشل المصدر وحده |
| فشل Cloudflare | تحقق من التوكن وAccount ID واسم المشروع وصلاحية Pages Edit |
| فشل تحميل النسخة السابقة | إن كان 404 فهذا أول نشر؛ وإلا يتوقف التشغيل ولا ينشر نسخة ناقصة |
| تشغيلان متزامنان | `concurrency` يمنعهما، و`cancel-in-progress: false` يحمي النشر الجاري |
| الجدولة لا تعمل | تأكد أن الـ Workflow على الفرع الافتراضي وأن Actions مفعّل |

---

## 15) `app_config.json` — التحكم عن بُعد

```json
{
  "schema_version": 1,
  "config_version": 1,
  "updated_at": "2026-11-29T10:21:15Z",
  "refresh_interval_minutes": 30,
  "min_importance_score": 2,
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

قواعد التطبيق (يجب أن يلتزم بها تطبيق Flutter لاحقاً):

- يحتفظ التطبيق بقيم افتراضية داخله.
- يجلب الإعدادات عند توفر الإنترنت، ويستخدم آخر نسخة سليمة عند الفشل.
- يتحقق من `schema_version` ويتجاهل القيم غير المعروفة أو غير الصالحة.
- ملف إعدادات تالف لا يوقف التطبيق.
- `config_version` لتتبع التغييرات.

> JSON يغيّر **الإعدادات والسلوك المدعوم مسبقاً فقط**؛ لا يضيف شاشات أو وظائف برمجية جديدة.

### الفصل بين إعدادات الخادم وإعدادات التطبيق

- تعديل `backend/sources.json` في GitHub يغيّر سلوك الجمع السحابي بعد تشغيل الـ Workflow.
- تفعيل/إيقاف مصدر داخل تطبيق Flutter محلياً **لا يغيّر** الجمع على الخادم.
- `public_data/sources_public.json` للعرض فقط، وليس للتحكم في الخادم.

---

## 16) `ads_config.json` — إعلانات مستقبلية

```json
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

- معطّل افتراضياً ولا يحتوي أي مفاتيح AdMob.
- تفعيله وحده لا يكفي: يجب أن يكون تطبيق Flutter مسبقاً يدعم مزود الإعلانات وأماكن العرض.

---

## 17) مخطط البيانات المنشورة

### `latest.json`

```json
{
  "schema_version": 1,
  "generated_at": "2026-11-29T10:21:15Z",
  "articles": [
    {
      "id": "sha256...",
      "title": "عنوان الخبر",
      "content": "النص المتاح من الخلاصة",
      "summary_ar": "ملخص عربي من جملة واحدة.",
      "url": "https://example.com/article",
      "image_url": null,
      "source_id": "aljazeera",
      "source_name": "الجزيرة",
      "source_type": "direct_rss",
      "category": "اقتصاد",
      "importance_score": 8,
      "published_at": "2026-11-29T08:00:00Z",
      "fetched_at": "2026-11-29T08:30:00Z",
      "classification_provider": "gemini",
      "classification_status": "classified"
    }
  ]
}
```

- `summary_ar` هو الحقل الرسمي للملخص في التطبيق (لا نُصدر `summary` مكرراً).
- `image_url` يأتي من الخلاصة فقط عند توفرها، وإلا `null`؛ والخبر لا يُحذف لغياب الصورة.
- `id` مبني على SHA-256 من (المصدر + العنوان المطبَّع)، لذلك يبقى ثابتاً حتى لو تغيّر الرابط (مثل فك روابط Google News).

### `social.json`

منشورات `fetchrss_facebook` و`telegram_public` فقط، مرتّبة من الأحدث للأقدم،
بحقول: `id`, `title`, `content`, `url`, `image_url`, `source_id`, `source_name`,
`source_type`, `published_at`, `fetched_at`.

### `meta.json`

إحصاءات التشغيل الفعلية (القسم 13).

### `sources_public.json`

قائمة المصادر العامة للعرض في التطبيق: `source_id`, `name`, `type`, `enabled`, `url`,
`region`, `language`. لا تحتوي أي إعدادات داخلية أو ملاحظات.

---

## 18) سياسة الاحتفاظ

| الملف | الحد |
|---|---|
| `latest.json` | أحدث 200 خبر |
| `social.json` | أحدث 200 منشور |
| مدة الاحتفاظ | 60 يوماً (`RETENTION_DAYS`) |

- العناصر القديمة التي اختفت من الخلاصة تبقى ضمن المدة.
- التصنيف السابق يُحفظ ولا يُعاد.
- فشل مصدر واحد لا يصفّر بياناته المنشورة.

---

## 19) حدود المجانية والقيود التشغيلية

- **GitHub Actions:** دقائق مجانية محدودة للحسابات الخاصة؛ للمستودعات العامة غالباً مجانية.
  الجدولة قد تتأخر أو تتعطل بعد خمول.
- **Gemini:** حصة مجانية محدودة وقد تعيد `429`. النظام يتعامل معها وينتقل للبديل.
- **Groq / OpenRouter:** حدود مجانية متغيرة. لا تضمن استمرارية أي نموذج مجاني.
- **Cloudflare Pages:** حد نشر شهري على الخطة المجانية (راجع لوحة Cloudflare).
- **المصادر:** قد تحجب الخلاصات أو تغيّر بنيتها؛ لذلك العزل والاحتياط ضروريان.
- لا يمكن ضمان المجانية الدائمة؛ راقب `meta.json` وسجلات الـ Workflow.

---

## 20) الأمان

- لا تُطبع المفاتيح في السجلات، ويُنقّى نص الأخطاء من أي `api_key`/`token`.
- حدود لحجم الاستجابات (`MAX_RESPONSE_BYTES`) وTimeouts.
- لا يُنفَّذ أي كود قادم من الأخبار، وتُعامل نصوصها كبيانات غير موثوقة.
- لا تجاوز لجدران الدفع أو الحماية، ولا scraping ثقيل أو متصفح آلي.
- `.env` و`.work/` مستثنيان من Git.
- الـ Workflow يستخدم `permissions: contents: read` فقط.

---

## 21) أوامر مفيدة

```bash
# التحقق من sources.json فقط
python backend/collector.py --check-sources

# جمع فقط (دون تصنيف)
python backend/collector.py

# تصنيف وتوليد الملفات
python backend/classifier.py

# التحقق من كل ملفات النشر
python backend/validator.py public_data

# اختبارات
python -m unittest discover -s backend/tests -v
```

---

## 22) روابط ملفات JSON المنشورة

بعد النشر تصبح متاحة على:

```
https://<project>.pages.dev/latest.json
https://<project>.pages.dev/social.json
https://<project>.pages.dev/meta.json
https://<project>.pages.dev/app_config.json
https://<project>.pages.dev/ads_config.json
https://<project>.pages.dev/sources_public.json
```

---

## ملاحظات نهائية

- تم توليد `public_data/` الحالية من تشغيل حقيقي على الشبكة (أخبار حقيقية) وليس من Fixtures.
- Fixtures موجودة فقط داخل `backend/tests/fixtures/` ولا تُنشر.
- أسماء النماذج قابلة للتعديل عبر Variables؛ إن تغيّر اسم نموذج، عدّله دون تعديل الكود.
- عند إضافة مصدر جديد: تحقق من الرابط يدوياً أولاً، ثم أضفه، ثم شغّل الاختبارات.
