# نشر Flutter Web + بيانات JSON على Cloudflare Pages

آخر تحديث: 2026-12-02

## سبب المشكلة السابقة

كان Workflow يرفع مجلد `public_data` وحده كموقع ثابت. النتيجة:

- لا يوجد `index.html` لتطبيق Flutter Web.
- طلبات `/latest.json` وغيرها قد تُعاد كصفحة HTML بدل JSON، أو تُخدَّم
  بترويسة `text/html`، فيفشل التطبيق في قراءة البيانات.

## الحل المطبَّق في `fetch_and_publish.yml`

1. `flutter build web --release` مع
   `--dart-define=NEWS_API_BASE_URL=$PUBLIC_DATA_BASE_URL`.
2. نسخ ملفات JSON الستة من `public_data/` إلى `app/build/web/`:

   `latest.json`, `social.json`, `meta.json`, `app_config.json`,
   `ads_config.json`, `sources_public.json`

3. إنشاء `_headers` يفرض:
   - `Content-Type: application/json; charset=utf-8` لكل `*.json`
   - `Access-Control-Allow-Origin: *` للقراءة من تطبيق الجوال
   - `Cache-Control: public, max-age=300, must-revalidate`
   - `X-Content-Type-Options: nosniff` لبقية الملفات
4. إنشاء `_redirects` لدعم مسارات Flutter (`/* /index.html 200`) مع بقاء
   الملفات الثابتة (JSON) بأولوية أعلى من الـ SPA fallback.
5. نشر `app/build/web` (وليس `public_data`) عبر Wrangler.

## المتطلبات في GitHub

| النوع | الاسم | القيمة |
|---|---|---|
| Secret | `CLOUDFLARE_API_TOKEN` | توكن Pages API |
| Secret | `CLOUDFLARE_ACCOUNT_ID` | معرّف الحساب |
| Variable | `CLOUDFLARE_PAGES_PROJECT` | اسم مشروع Pages |
| Variable | `PUBLIC_DATA_BASE_URL` | أصل الموقع، مثال `https://name.pages.dev` |

بدون `CLOUDFLARE_PAGES_PROJECT` لا يُنفَّذ البناء أو النشر، ويظهر تحذير فقط.
هذا مقصود حتى لا يُدَّعى نشر لم يحدث.

## التحقق بعد النشر (إلزامي)

```bash
BASE="https://<site>"
for f in latest social meta app_config ads_config sources_public; do
  curl -sS -o /dev/null -w "$f %{http_code} %{content_type}\n" "$BASE/$f.json"
done
```

يجب أن تكون النتائج `200` و`application/json`، مع نجاح قراءة JSON:

```bash
curl -sS "https://<site>/latest.json" | python -c "import json,sys;d=json.load(sys.stdin);print(d['schema_version'],len(d['articles']))"
```

## الحالة الحالية

**لم يُنفَّذ نشر إنتاجي.** لا تتوفر بيانات اعتماد Cloudflare في هذه البيئة،
لذلك لا يمكن تأكيد `200` أو `application/json` على نطاق حقيقي. البناء المحلي
لـ Flutter Web نجح، وملفات JSON موجودة وصالحة محلياً.
