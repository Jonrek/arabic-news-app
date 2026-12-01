# AGENTS.md — قواعد العمل على واجهة تطبيق «أخبار»

هذا الملف إلزامي لكل وكيل أو مطوّر يعمل داخل `app/`.
مخالفة أي بند هنا تُعدّ خطأً في التسليم، لا اختياراً أسلوبياً.

---

## 1. نطاق المسؤولية

| المسار | الصلاحية |
|---|---|
| `app/**` | ملكي — أُنشئ وأعدّل بحرية |
| `backend/**` | **قراءة فقط** — ممنوع التعديل |
| `public_data/**` | **قراءة فقط** — ممنوع التعديل أو إعادة التوليد |
| `.github/**` | **قراءة فقط** — ممنوع التعديل |
| `.env`, `CLOUD_SETUP.md`, `backend_tests_run.sh` | **قراءة فقط** |

أي تعديل خارج `app/` يتطلب: سبباً موثّقاً في `FINAL_REPORT.md` + موافقة صريحة من المستخدم.

الجزء السحابي مكتمل ومختبر (75 اختباراً). لا يُعاد بناؤه ولا تُغيَّر طريقة عمل `collector.py` أو `classifier.py`.

---

## 2. الحزم الممنوعة (نهائياً)

```
hive, hive_ce, isar, isar_community, sqflite (مباشرة),
freezed, json_serializable, build_runner لنماذج JSON,
StateProvider, StateNotifierProvider, ChangeNotifierProvider,
GetX, flutter_bloc
```

- `build_runner` مسموح **فقط** لتوليد Drift.
- لا توليد كود لنماذج JSON إطلاقاً.
- `sqflite` قد تظهر كمورّد غير مباشر عبر `cached_network_image` → `flutter_cache_manager`. هذا مسموح ومقصود، ولا يُستخدم لتخزين بيانات التطبيق. موثّق في `FINAL_REPORT.md`.

## 3. الحزم المعتمدة

`flutter_riverpod ^3.5.0` · `drift ^2.35.1` · `drift_flutter ^0.3.1` ·
`drift_fts5_query ^1.0.0` · `go_router ^14.0.0` · `shared_preferences ^2.3.0` ·
`flutter_secure_storage ^9.2.0` · `dart_rss ^3.0.3` · `http ^1.2.0` ·
`url_launcher ^6.3.0` · `cached_network_image ^3.4.0` · `share_plus ^10.0.0`

- لا تُضاف حزمة جديدة قبل إثبات أن المطلوب غير ممكن بالحزم أعلاه.
- لا يُغيَّر إصدار بصمت. أي تغيير يُوثَّق في `FINAL_REPORT.md` مع سببه.
- `flutter_secure_storage` مُضمّنة كخط أساس فقط؛ لا أسرار في التطبيق ولا مفاتيح AI.

## 4. النماذج (Models)

كل نموذج JSON كلاس Dart يدوي:

```dart
factory Model.fromJson(Map<String, dynamic> json)
Map<String, dynamic> toJson()
```

قواعد إلزامية:
- `fromJson` متسامح: الحقل الناقص أو `null` لا يُسقط الكائن كله.
- التحويل صريح: `(json['x'] as num?)?.toInt()`، لا `as int` مباشر.
- التواريخ: ISO-8601 UTC بـ `Z` → `DateTime.parse(...).toUtc()`؛ الفشل → قيمة احتياطية موثّقة.
- لا `dynamic` يخرج من طبقة `data/` إلى `domain/`.

## 5. Riverpod 3

- الحالة عبر `Notifier` و`AsyncNotifier` فقط.
- `Provider` لحقن الخدمات الثابتة فقط (DB، HTTP، Config).
- ممنوع `StateProvider` / `ChangeNotifierProvider` / `StreamProvider` لإدارة تدفقات الواجهة.
- الاستماع لتدفقات Drift يتم داخل `AsyncNotifier` مع حفظ الاشتراك وإلغائه في `ref.onDispose`.
- تحقّق من `ref.mounted` بعد كل `await` قبل تعديل الحالة.
- Automatic Retry مفعّل افتراضياً في Riverpod 3: أي مزوّد يملك آثاراً جانبية (حفظ، زيادة أوزان) يجب أن يعطّل إعادة المحاولة صراحةً.
- اختبارات المزوّدات عبر `ProviderContainer.test()`.

## 6. Drift

- الجداول في `lib/core/database/tables.drift` (مصدر الحقيقة الوحيد للمخطط).
- لا `NativeDatabase` في كود مشترك؛ الاتصال يُفتح في ملفات منفصلة:
  - `connection_native.dart` → `driftDatabase(native: DriftNativeOptions(shareAcrossIsolates: true))`
  - `connection_web.dart` → `DriftWebOptions(sqlite3Wasm: ..., driftWorker: ...)`
  - `connection.dart` → تصدير شرطي.
- كل تغيير مخطط يرفع `schemaVersion` ويضيف خطوة في `migrations/`.
- الأعمدة المفهرسة: `id`, `category`, `published_at`, `source_name`, `is_bookmarked`, `is_read`.
- `is_bookmarked` و`is_read` ملك المستخدم: لا تمسحهما المزامنة ولا التنظيف.
- التنظيف: حذف غير المحفوظ الأقدم من 7 أيام فقط. لا يمس `user_interest_weights` ولا `user_feedback_events`.

## 7. FTS5

- جدول افتراضي `articles_fts` بـ `content='articles'` و`content_rowid='rowid'` و`tokenize='unicode61'`.
- مشغلات `AFTER INSERT / AFTER DELETE / AFTER UPDATE` إلزامية ومتزامنة.
- مشغل UPDATE يستخدم أمر `'delete'` بالقيم القديمة ثم يُدرج الجديد.
- مدخل المستخدم **لا** يُمرَّر إلى `MATCH` خاماً أبداً. يُستخدم `FtsFilter` من `drift_fts5_query` (يقتبس كل كلمة).
- خطة بديلة مدروسة: `LIKE` مع تطبيع عربي للكلمات القصيرة/الجزئية أو عند نتيجة صفر.
- لا تدّعِ أن البحث يعمل على Web قبل اختباره فعلياً في Chrome.

## 8. RTL

- `Directionality(textDirection: TextDirection.rtl)` على جذر التطبيق، مع `locale: Locale('ar')`.
- لا تُقلب الشاشة يدوياً؛ استخدم `EdgeInsetsDirectional` و`AlignmentDirectional` و`Row` الطبيعية.
- تحقّق من: الأسهم، أيقونة الرجوع، ترتيب العناصر، محاذاة العناوين، شريط التصنيفات، حقول البحث، الأرقام، والنصوص المختلطة عربي/إنجليزي.

## 9. التصميم

- كل الألوان في `app_colors.dart`. لا `Color(0x...)` داخل Widget.
- كل الأنماط النصية في `app_typography.dart`.
- خطوط النظام مع `fontFamilyFallback` عربي واضح (لا تحميل خطوط وقت التشغيل، لا ملفات خطوط مضمّنة).
- ثلاث كثافات بطاقات فقط: `Featured` / `Standard` / `Compact`.
- لا ظلال ثقيلة، لا ألوان فاقعة، لا إطارات متعددة.
- احترام `MediaQuery.disableAnimations` و`reduce motion`.

## 10. سياسة API

- عنوان الـ API من `--dart-define=NEWS_API_BASE_URL=...` فقط.
- لا عنوان وهمي يُعرَض كأنه حقيقي. القيمة الافتراضية تُعلن بوضوح كـ«غير مهيّأ».
- التطبيق يقرأ 6 ملفات: `latest.json`, `social.json`, `meta.json`, `app_config.json`, `ads_config.json`, `sources_public.json` — كل ملف يُعالَج مستقلاً عند فشله.
- لا استدعاء لـ Gemini/Groq/OpenRouter من التطبيق. لا مفاتيح AI في الواجهة.
- Timeouts إلزامية. فشل الشبكة لا يعني شاشة فارغة.
- ETag/Last-Modified اختياري، وليس شرطاً لسلامة المزامنة.

## 11. التخصيص المحلي

- كل حساب الأوزان داخل Drift محلياً. لا يُرسل أي شيء إلى السحابة.
- الأوزان: Bigram −4.0 / Keyword −2.0 / Source −1.5 / Category −1.0.
- الإيجابي: Bigram +2.0 / Source +1.0.
- التلاشي: `w * pow(0.5, age_days / 30)`.
- كل تفاعل له `event_key` فريد يمنع التكرار العرضي (إعادة بناء، retry، فتح متكرر).
- التراجع يعكس نفس `weight_delta` المسجّل داخل Transaction واحدة، ومرة واحدة فقط.
- «إخفاء هذا الخبر» ≠ «غير مهتم بالموضوع». الأول لا يمسّ الأوزان.
- استبعاد «الأهم الآن» عند `min_importance_score` من `app_config.json` (الافتراضي 2.0). لا استبعاد في الخط الزمني ولا حذف من قاعدة البيانات.

## 12. الخصوصية

- لا تسجيل دخول، لا تتبّع، لا تحليلات، لا إعلانات مفعّلة.
- لا تُسجَّل الأسرار أو الرؤوس أو محتوى المستخدم في السجلات.
- `ads_config.enabled == false` يعني صفر مساحات إعلانية في الواجهة (لا عناصر فارغة).

## 13. اختبار المتصفح

إلزامي قبل إعلان الاكتمال:
- Chrome حقيقي عبر `flutter run -d chrome` (وليس Build فقط).
- المقاسات: 390×844، 768×1024، 1440×900.
- الوضعان النهاري والليلي، وRTL.
- فحص Console: أخطاء JS، طلبات فاشلة، CORS، Drift WASM، أصول مفقودة.
- تنفيذ السيناريوهات التفاعلية (حفظ، بحث، إعادة تحميل، غير مهتم، تراجع، وضع التوفير…).

## 14. الأوامر الإلزامية بعد كل Feature

```bash
cd app
flutter analyze
flutter test
```

- تغيير في قاعدة البيانات أو المخطط → `dart run build_runner build --delete-conflicting-outputs` ثم إعادة الاختبارات.
- تغيير في التكامل أو الشبكة → اختبار Chrome إضافي.

## 15. قواعد كتابة الكود

- ملف واحد = مسؤولية واحدة. لا شاشات ضخمة ولا `main.dart` شامل.
- لا أزرار شكلية بلا وظيفة.
- لا بيانات وهمية تُعرَض كأنها حقيقية.
- لا `print` في كود الإنتاج؛ استخدم `debugPrint` خلف `kDebugMode`.
- لا `// ignore:` بلا سبب مكتوب في نفس السطر.
