# الإشعارات — الحالة وخطوات التهيئة

آخر تحديث: 2026-12-02

## ما هو مكتمل ومختبَر

| العنصر | الحالة | المكان |
|---|---|---|
| مركز إشعارات محلي (Drift) | مكتمل | `lib/core/database/tables.drift` + `daos/notifications_dao.dart` |
| عدّاد غير المقروء + شارة في الشريط | مكتمل | `lib/shared/presentation/app_shell.dart` |
| شاشة الإشعارات: قراءة/تعليم الكل/مسح | مكتمل | `lib/features/notifications/presentation/notifications_screen.dart` |
| فتح الخبر عند النقر | مكتمل | نفس الشاشة (article_id أو رابط خارجي) |
| شرح الإذن قبل التفعيل | مكتمل | `lib/features/settings/presentation/settings_screen.dart` |
| تفضيلات التصنيفات | مكتملة | `app_preferences.dart` + شاشة الإعدادات |
| إخفاء الإشعارات افتراضياً | مكتمل | `NotificationSettings.defaults` |
| أداة إرسال FCM (dry-run افتراضي) | مكتملة ومختبَرة | `backend/tools/send_notification.py` |
| Workflow يدوي `workflow_dispatch` | مكتمل | `.github/workflows/send_notification.yml` |
| إرسال عاجل تلقائي محمي | مكتمل ومُعطَّل افتراضياً | `fetch_and_publish.yml` + `ENABLE_BREAKING_NOTIFICATIONS` |

## ما لم يُنفَّذ بعد (بصراحة)

**استقبال FCM داخل تطبيق Flutter غير مهيأ وغير مختبَر.** لا يوجد
`google-services.json` ولا إعداد Firebase Web ولا VAPID key ولا حساب خدمة،
لذلك لم تُضَف حزم FlutterFire ولم يُدَّعَ أن الدفع الفوري يعمل.

ما يعمل الآن فعلياً:
- كل إشعار يصل التطبيق (أو يُنشأ محلياً) يُحفظ في مركز الإشعارات المحلي.
- الإرسال الفعلي من الخادم عبر FCM HTTP v1 يعمل فقط عند ضبط حساب الخدمة.
- الأداة ترفض الإرسال بدل ادّعاء النجاح عند غياب المفاتيح.

## خطوات التهيئة الكاملة (عند توفر بيانات Firebase)

1. أنشئ مشروع Firebase وأضف تطبيق Android (package name الحالي) وتطبيق Web.
2. ضع `app/android/app/google-services.json`.
3. أضف `firebase_core` و`firebase_messaging` إلى `app/pubspec.yaml`
   (لا تُضَف قبل توفر الإعدادات، لأن التطبيق يفشل عند الإقلاع بدونها).
4. أضف خدمة استقبال:
   - `Firebase.initializeApp()` داخل `try/catch` مع تعطيل واضح عند الفشل.
   - طلب الإذن **بعد** شرح الشاشة الحالي، وليس عند أول إقلاع.
   - `onMessage` → حفظ في `NotificationsDao`.
   - `onMessageOpenedApp` / `getInitialMessage` → `context.push('/article/<id>')`.
   - الاشتراك في مواضيع التصنيفات (`news_all`, `news_breaking`, ...) بحسب
     `NotificationSettings`.
5. أضف `firebase-messaging-sw.js` في `app/web/` مع إعداد Web.
6. في GitHub:
   - Secret: `FCM_SERVICE_ACCOUNT_JSON` (محتوى JSON لحساب الخدمة).
   - Variable: `ENABLE_BREAKING_NOTIFICATIONS=true` عند الرغبة في الإرسال التلقائي.
   - Variable اختياري: `BREAKING_NOTIFICATION_THRESHOLD` (افتراضي 9).

## ضوابط الأمان المطبَّقة

- لا رموز FCM ولا مفاتيح في `public_data`.
- لا واجهة API عامة لتسجيل الرموز أو الإرسال؛ الإرسال من GitHub Actions فقط.
- الإرسال عبر topic وليس عبر جدول رموز أجهزة.
- `dry-run` افتراضي في كل مسارات الإرسال اليدوي.
- منع تكرار الخبر العاجل عبر ملف حالة محفوظ في cache، و`--force` لإعادة الإرسال صراحةً.
- لا تُطبع أسرار أو رموز وصول في السجلات.

## التحقق المحلي

```powershell
cd "D:\open code project\flutter broject\app news"
python -m unittest backend.tests.test_send_notification -v

# معاينة فقط، لا تحتاج مفاتيح
python backend/tools/send_notification.py --title "اختبار" --body "نص" --dry-run
```
