import 'dart:async';

import 'package:arabic_news/shared/models/app_notification.dart';
import 'package:arabic_news/shared/providers/database_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Duration? _noRetry(int retryCount, Object error) => null;

final AsyncNotifierProvider<NotificationsController, List<AppNotification>>
    notificationsProvider =
    AsyncNotifierProvider<NotificationsController, List<AppNotification>>(
  NotificationsController.new,
  retry: _noRetry,
);

/// مركز الإشعارات: تدفق Drift واحد، وحفظ حالة القراءة محلياً فقط.
class NotificationsController extends AsyncNotifier<List<AppNotification>> {
  StreamSubscription<List<AppNotification>>? _subscription;

  @override
  Future<List<AppNotification>> build() async {
    final dao = ref.watch(notificationsDaoProvider);
    await _subscription?.cancel();
    _subscription = dao.watchAll().listen(
      (items) {
        if (ref.mounted) state = AsyncData(items);
      },
      onError: (Object error, StackTrace stack) {
        if (ref.mounted) state = AsyncError(error, stack);
      },
    );
    ref.onDispose(() {
      final sub = _subscription;
      _subscription = null;
      unawaited(sub?.cancel());
    });
    return dao.watchAll().first;
  }

  Future<void> markRead(String id) async {
    await ref.read(notificationsDaoProvider).markRead(id);
  }

  Future<void> markAllRead() async {
    await ref.read(notificationsDaoProvider).markAllRead();
  }

  Future<void> clearAll() async {
    await ref.read(notificationsDaoProvider).deleteAll();
  }
}
