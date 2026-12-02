import 'dart:async';

import 'package:arabic_news/core/notifications/fcm_background.dart';
import 'package:arabic_news/core/providers/core_providers.dart';
import 'package:arabic_news/core/providers/settings_providers.dart';
import 'package:arabic_news/core/router/app_router.dart';
import 'package:arabic_news/shared/providers/database_providers.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart' hide NotificationSettings;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// حالة FCM داخل الجلسة الحالية.
///
/// لا تطلب الإذن تلقائياً؛ الطلب يحدث فقط بعد شرح الإعدادات وموافقة المستخدم.
class FcmRuntimeState {
  const FcmRuntimeState({
    required this.firebaseReady,
    required this.permissionStatus,
    required this.lastError,
  });

  final bool firebaseReady;
  final AuthorizationStatus permissionStatus;
  final String? lastError;

  static const unavailable = FcmRuntimeState(
    firebaseReady: false,
    permissionStatus: AuthorizationStatus.notDetermined,
    lastError: null,
  );

  FcmRuntimeState copyWith({
    bool? firebaseReady,
    AuthorizationStatus? permissionStatus,
    String? lastError,
    bool clearError = false,
  }) {
    return FcmRuntimeState(
      firebaseReady: firebaseReady ?? this.firebaseReady,
      permissionStatus: permissionStatus ?? this.permissionStatus,
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }
}

final NotifierProvider<FcmService, FcmRuntimeState> fcmServiceProvider =
    NotifierProvider<FcmService, FcmRuntimeState>(
  FcmService.new,
  retry: _noRetry,
);

Duration? _noRetry(int retryCount, Object error) => null;

/// تنسيق FCM: استقبال، حفظ محلي، اشتراكات، وتنقّل عند الضغط.
class FcmService extends Notifier<FcmRuntimeState> {
  // ignore: cancel_subscriptions - cancelled in ref.onDispose
  StreamSubscription<RemoteMessage>? _onMessage;
  // ignore: cancel_subscriptions - cancelled in ref.onDispose
  StreamSubscription<RemoteMessage>? _onMessageOpenedApp;
  bool _listenersReady = false;
  bool _initialMessageHandled = false;
  String? _lastSubscribedTopicSignature;

  @override
  FcmRuntimeState build() {
    ref.onDispose(() {
      final onMessage = _onMessage;
      final onOpened = _onMessageOpenedApp;
      _onMessage = null;
      _onMessageOpenedApp = null;
      unawaited(onMessage?.cancel());
      unawaited(onOpened?.cancel());
    });
    return FcmRuntimeState.unavailable;
  }

  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  /// تهيئة المستمعات مرة واحدة بعد جاهزية Firebase.
  Future<void> ensureInitialized() async {
    if (!_firebaseReady) {
      state = state.copyWith(firebaseReady: false);
      return;
    }
    state = state.copyWith(firebaseReady: true, clearError: true);
    if (_listenersReady) return;
    _listenersReady = true;

    _onMessage = FirebaseMessaging.onMessage.listen((message) async { // ignore: cancel_subscriptions - cancelled in ref.onDispose
      await _saveMessage(message);
    });

    _onMessageOpenedApp =
        FirebaseMessaging.onMessageOpenedApp.listen((message) async { // ignore: cancel_subscriptions - cancelled in ref.onDispose
      await _handleOpenedMessage(message);
    });

    await _handleInitialMessage();
    await syncSubscriptions();
  }

  Future<void> _handleInitialMessage() async {
    if (_initialMessageHandled || !_firebaseReady) return;
    _initialMessageHandled = true;
    try {
      final message = await FirebaseMessaging.instance.getInitialMessage();
      if (message != null) {
        await _handleOpenedMessage(message);
      }
    } catch (e) {
      debugPrint('[fcm] initial message failed: $e');
    }
  }

  Future<void> _saveMessage(RemoteMessage message) async {
    final notification = appNotificationFromRemoteMessage(message);
    if (notification == null) return;
    try {
      final prefs = ref.read(preferencesProvider);
      final enabled = await prefs.getNotificationsEnabled();
      if (!enabled) return;
      final category = notification.category;
      if (category != null && category.isNotEmpty) {
        final categoryEnabled =
            await prefs.isNotificationCategoryEnabled(category);
        if (!categoryEnabled) return;
      }
      await ref.read(notificationsDaoProvider).save(notification);
    } catch (e) {
      debugPrint('[fcm] save failed: $e');
    }
  }

  Future<void> _handleOpenedMessage(RemoteMessage message) async {
    await _saveMessage(message);
    final data = message.data;
    final articleId = (data['article_id'] as String?)?.trim();
    if (articleId != null && articleId.isNotEmpty) {
      scheduleMicrotask(() {
        unawaited(ref.read(appRouterProvider).push('/article/$articleId'));
      });
      return;
    }
    final link = (data['link'] as String?)?.trim();
    if (link != null && link.isNotEmpty) {
      // الروابط الخارجية تُفتح من شاشة الإشعارات؛ عند الضغط من النظام
      // نوجّه المستخدم لمركز الإشعارات حيث يمكن فتح الرابط بأمان.
      scheduleMicrotask(() {
        unawaited(ref.read(appRouterProvider).push('/notifications'));
      });
    }
  }

  /// طلب إذن النظام بعد شرح الفائدة للمستخدم.
  ///
  /// لا يُستدعى عند الإقلاع؛ يُستدعى فقط من تدفق تفعيل الإشعارات في الإعدادات.
  Future<AuthorizationStatus> requestPermissionAfterExplanation() async {
    if (!_firebaseReady) {
      state = state.copyWith(
        firebaseReady: false,
        lastError: 'Firebase غير مهيأ على هذا الجهاز.',
      );
      return AuthorizationStatus.notDetermined;
    }
    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        announcement: false,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
      );
      state = state.copyWith(
        permissionStatus: settings.authorizationStatus,
        clearError: true,
      );
      await syncSubscriptions();
      return settings.authorizationStatus;
    } catch (e) {
      debugPrint('[fcm] permission request failed: $e');
      state = state.copyWith(lastError: 'تعذّر طلب إذن الإشعارات.');
      return AuthorizationStatus.notDetermined;
    }
  }

  /// مزامنة الاشتراكات مع إعدادات الإشعارات المحلية.
  Future<void> syncSubscriptions() async {
    if (!_firebaseReady) return;
    final settings = ref.read(notificationSettingsProvider).value ??
        NotificationSettings.defaults;
    final signature = settings.enabled ? 'enabled' : 'disabled';
    if (_lastSubscribedTopicSignature == signature) return;
    _lastSubscribedTopicSignature = signature;
    try {
      if (settings.enabled) {
        await FirebaseMessaging.instance.subscribeToTopic('news_all');
      } else {
        await FirebaseMessaging.instance.unsubscribeFromTopic('news_all');
      }
    } catch (e) {
      _lastSubscribedTopicSignature = null;
      debugPrint('[fcm] topic sync failed: $e');
    }
  }
}

/// مزوّد تهيئة يُراقَب من واجهة التطبيق لتشغيل مستمعات FCM عند الجاهزية.
final Provider<void> fcmBootstrapProvider = Provider<void>((ref) {
  final service = ref.read(fcmServiceProvider.notifier);
  Future<void>.microtask(service.ensureInitialized);
  ref.listen(notificationSettingsProvider, (_, _) {
    unawaited(service.syncSubscriptions());
  });
});
