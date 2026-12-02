# الإشعارات — الحالة وخطوات التهيئة

آخر تحديث: 2026-12-02

## ما هو مكتمل

| العنصر | الحالة | المكان |
|---|---|---|
| `google-services.json` (Android) | موجود ومتحقق | `android/app/google-services.json` |
| Google Services Gradle plugin | مضاف | `android/settings.gradle.kts`, `android/app/build.gradle.kts` |
| `firebase_core` + `firebase_messaging` | مضافان | `pubspec.yaml` |
| `firebase_options.dart` (Android) | مُنشأ | `lib/firebase_options.dart` |
| تهيئة Firebase عند الإقلاع | مكتملة داخل `try/catch` | `lib/main.dart` |
| معالج خلفية FCM | مكتمل | `lib/core/notifications/fcm_background.dart` |
| خدمة FCM (مقدمة/خلفية/ضغط/اشتراكات) | مكتملة | `lib/core/notifications/fcm_service.dart` |
| حفظ رسائل FCM في Drift | مكتمل | `NotificationsDao.save` + تحويل RemoteMessage |
| طلب إذن النظام بعد شرح الإعدادات | مكتمل | `lib/features/settings/presentation/settings_screen.dart` |
| عدم طلب الإذن عند أول تشغيل | مؤكد | لا استدعاء طلب إذن خارج تدفق التفعيل |
| مركز إشعارات محلي | مكتمل | `tables.drift` + DAO + شاشة الإشعارات |
| إذن Android 13+ | مضاف | `android/app/src/main/AndroidManifest.xml` (`POST_NOTIFICATIONS`) |

## سلوك الاستقبال

- **المقدمة (`onMessage`)**: تُحوّل الرسالة إلى `AppNotification` وتُحفظ في Drift.
- **الخلفية/المنتهية (معالج الخلفية)**: يهيّئ Firebase في isolate الخلفية، يحفظ الإشعار في Drift، ثم يغلق الاتصال.
- **الضغط على الإشعار (`onMessageOpenedApp` / `getInitialMessage`)**: يحفظ الإشعار (idempotent) ثم ينتقل إلى `/article/<id>` إن وجد `article_id`، وإلا إلى مركز الإشعارات عند وجود رابط.
- **الاشتراك**: عند تفعيل الإشعارات يشترك التطبيق في topic `news_all`؛ عند التعطيل يلغي الاشتراك.

## ما بقي في Firebase Console / النشر

1. **Cloud Messaging API (V1)**: تأكد أنه مفعّل في مشروع Firebase/Google Cloud للمشروع `arabic-news-app-51356`.
2. **حساب خدمة للإرسال**: أنشئ/نزّل Service Account JSON وضعه في GitHub Secret `FCM_SERVICE_ACCOUNT_JSON` (لا تضعه في المستودع).
3. **اختبار إرسال حقيقي**: استخدم `backend/tools/send_notification.py` مع `--dry-run` أولاً، ثم إرسالًا يدويًا محدودًا بعد ضبط السر. لا ترسل إشعارات جماعية أثناء الاختبار.
4. **iOS/Web**: غير مهيأين في هذا التغيير. إعداد Web يتطلب `firebase_options` للويب و`firebase-messaging-sw.js` وVAPID key.
5. **التحقق على جهاز Android حقيقي/محاكي مع خدمات Google Play**: مطلوب للتأكد من استلام FCM فعليًا؛ لم يُنفذ هنا.

## ضوابط الأمان

- لا تُطبع مفاتيح/أسرار في السجلات.
- لا يوجد إرسال جماعي تلقائي في هذا التغيير.
- الإشعارات تُحفظ محليًا في Drift؛ لا تُرسل بيانات اهتمام إضافية للخادم.
- طلب إذن النظام يحدث فقط بعد شرح الفائدة وموافقة المستخدم.

## التحقق المحلي

```powershell
cd "D:\open code project\flutter broject\app news\app"
flutter analyze
flutter test
```

لإرسال تجريبي من الخلفية (معاينة فقط، بدون مفاتيح):

```powershell
cd "D:\open code project\flutter broject\app news"
python backend/tools/send_notification.py --title "اختبار" --body "نص" --dry-run
```