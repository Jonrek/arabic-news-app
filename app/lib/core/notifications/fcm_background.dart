import 'package:arabic_news/core/database/app_database.dart' as db;
import 'package:arabic_news/core/database/daos/notifications_dao.dart';
import 'package:arabic_news/core/preferences/app_preferences.dart';
import 'package:arabic_news/firebase_options.dart';
import 'package:arabic_news/shared/models/app_notification.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// معالج رسائل FCM في الخلفية/الحالة المنتهية.
///
/// يعمل في isolate منفصل؛ لذلك يهيّئ Firebase ويفتح اتصال Drift محلياً
/// ثم يغلقه بعد الحفظ. لا يطلب أذونات ولا يرسل بيانات إلى الشبكة.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint('[fcm] background init failed: $e');
    return;
  }

  final notification = appNotificationFromRemoteMessage(message);
  if (notification == null) return;

  try {
    final prefs = AppPreferences(SharedPreferencesAsync());
    final enabled = await prefs.getNotificationsEnabled();
    if (!enabled) return;
    final category = notification.category;
    if (category != null && category.isNotEmpty) {
      final categoryEnabled =
          await prefs.isNotificationCategoryEnabled(category);
      if (!categoryEnabled) return;
    }
  } catch (e) {
    debugPrint('[fcm] background preference check failed: $e');
    return;
  }

  db.AppDatabase? database;
  try {
    database = db.AppDatabase();
    await NotificationsDao(database).save(notification);
  } catch (e) {
    debugPrint('[fcm] background save failed: $e');
  } finally {
    await database?.close();
  }
}

/// تحويل رسالة FCM إلى إشعار محلي.
///
/// تُفضَّل حقول `data` لأنها تبقى متاحة في جميع حالات التسليم.
AppNotification? appNotificationFromRemoteMessage(RemoteMessage message) {
  final data = message.data;
  final notification = message.notification;
  final title = (data['title'] as String?)?.trim().isNotEmpty == true
      ? (data['title'] as String).trim()
      : notification?.title?.trim();
  if (title == null || title.isEmpty) return null;

  final body = (data['body'] as String?)?.trim().isNotEmpty == true
      ? (data['body'] as String).trim()
      : (notification?.body ?? '').trim();

  final id = (data['notification_id'] as String?)?.trim().isNotEmpty == true
      ? (data['notification_id'] as String).trim()
      : (message.messageId?.trim().isNotEmpty == true
          ? message.messageId!.trim()
          : 'fcm-${DateTime.now().microsecondsSinceEpoch}');

  final createdAt = DateTime.tryParse(
        (data['created_at'] as String?) ?? '',
      )?.toUtc() ??
      message.sentTime?.toUtc() ??
      DateTime.now().toUtc();

  String? clean(Object? value) {
    final v = value?.toString().trim();
    return (v == null || v.isEmpty) ? null : v;
  }

  return AppNotification(
    id: id,
    title: title,
    body: body,
    kind: clean(data['kind']) ?? 'manual',
    isRead: false,
    createdAt: createdAt,
    receivedAt: DateTime.now().toUtc(),
    category: clean(data['category']),
    articleId: clean(data['article_id']),
    link: clean(data['link']),
  );
}
