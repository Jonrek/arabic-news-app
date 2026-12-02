# أخبار — تطبيق Flutter

تطبيق أخبار عربي مبني بـ Flutter، يقرأ ستة ملفات JSON ثابتة من نطاق بيانات عام، ويخزّنها محلياً في Drift، ويخصّص ترتيب الأخبار على الجهاز دون تسجيل دخول أو تتبّع.

- الواجهة: عربية RTL بالكامل، ثيم نهاري/ليلي يتبع النظام، تصميم متجاوب (هاتف/تابلت/سطح مكتب).
- البيانات: `latest.json`, `social.json`, `meta.json`, `app_config.json`, `ads_config.json`, `sources_public.json`.
- العنوان يُمرَّر وقت البناء: `--dart-define=NEWS_API_BASE_URL=https://...`. بدون هذا التعريف يظهر التطبيق حالة «غير مهيّأ» ولا يستخدم أي عنوان وهمي.
- التخزين المحلي: Drift (SQLite على الأجهزة، WASM على الويب) مع FTS5 للبحث العربي.
- الإشعارات: مركز إشعارات محلي داخل التطبيق؛ إرسال FCM الفعلي يحتاج تهيئة Firebase (انظر `PUSH_NOTIFICATIONS.md`).

## التشغيل محلياً

```bash
flutter pub get
flutter run -d chrome --dart-define=NEWS_API_BASE_URL=http://127.0.0.1:8080
```

يُشترط وجود خادم ثابت يخدم ملفات `public_data/` على العنوان أعلاه.

## البناء للويب

```bash
flutter build web --release --no-web-resources-cdn \
  --dart-define=NEWS_API_BASE_URL=https://YOUR_DOMAIN
```

يُنسخ ناتج البناء إلى `build/web`. ملفات JSON تُنشر بجانب التطبيق (انظر `CLOUDFLARE_DEPLOY.md`).

## الفحص والاختبار

```bash
flutter analyze
flutter test
```

فحص Chrome الحقيقي (Playwright) موثّق في `FINAL_REPORT.md` مع لقطات الشاشة في `qa_screens/`.

## بنية المشروع

```text
lib/
  core/        الشبكة، قاعدة البيانات، الثيم، التفضيلات، التوجيه
  features/    الأخبار، البحث، المحفوظات، المحليات، الاجتماعي، المصادر،
               الأسعار، الإشعارات، الإعدادات، المزامنة، الموقع، التهيئة
  shared/      النماذج، المخططات (mappers)، الودجات، مقدّمو الحالة
test/          اختبارات الوحدة والودجات وقاعدة البيانات
web/           قالب الويب وموارد Drift (sqlite3.wasm)
```

## ملاحظات

- لا أسرار ولا مفاتيح AI داخل التطبيق.
- لا إعلانات ما دام `ads_config.enabled == false`.
- `build/` و`.dart_tool/` غير مُتتبَّعين في Git.
