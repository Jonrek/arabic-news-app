import 'package:arabic_news/core/providers/core_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// وضع العرض، محفوظ محلياً.
final AsyncNotifierProvider<ThemeModeController, ThemeMode>
    themeModeProvider = AsyncNotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
  retry: _noRetry,
);

class ThemeModeController extends AsyncNotifier<ThemeMode> {
  @override
  Future<ThemeMode> build() => ref.read(preferencesProvider).getThemeMode();

  Future<void> set(ThemeMode mode) async {
    state = AsyncData(mode);
    await ref.read(preferencesProvider).setThemeMode(mode);
  }
}

/// الإعدادات العامة التي تؤثر على العرض والمزامنة.
class AppSettings {
  const AppSettings({
    required this.dataSaving,
    required this.socialEnabled,
    required this.personalizationEnabled,
  });

  final bool dataSaving;
  final bool socialEnabled;
  final bool personalizationEnabled;

  AppSettings copyWith({
    bool? dataSaving,
    bool? socialEnabled,
    bool? personalizationEnabled,
  }) {
    return AppSettings(
      dataSaving: dataSaving ?? this.dataSaving,
      socialEnabled: socialEnabled ?? this.socialEnabled,
      personalizationEnabled:
          personalizationEnabled ?? this.personalizationEnabled,
    );
  }

  static const defaults = AppSettings(
    dataSaving: false,
    socialEnabled: true,
    personalizationEnabled: true,
  );
}

final AsyncNotifierProvider<SettingsController, AppSettings>
    settingsProvider = AsyncNotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
  retry: _noRetry,
);

class SettingsController extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() async {
    final prefs = ref.read(preferencesProvider);
    return AppSettings(
      dataSaving: await prefs.getDataSaving(),
      socialEnabled: await prefs.getSocialEnabled(),
      personalizationEnabled: await prefs.getPersonalizationEnabled(),
    );
  }

  Future<void> setDataSaving(bool value) async {
    final current = state.value ?? AppSettings.defaults;
    state = AsyncData(current.copyWith(dataSaving: value));
    await ref.read(preferencesProvider).setDataSaving(value);
  }

  Future<void> setSocialEnabled(bool value) async {
    final current = state.value ?? AppSettings.defaults;
    state = AsyncData(current.copyWith(socialEnabled: value));
    await ref.read(preferencesProvider).setSocialEnabled(value);
  }

  Future<void> setPersonalizationEnabled(bool value) async {
    final current = state.value ?? AppSettings.defaults;
    state = AsyncData(current.copyWith(personalizationEnabled: value));
    await ref.read(preferencesProvider).setPersonalizationEnabled(value);
  }

  Future<void> reset() async {
    state = const AsyncData(AppSettings.defaults);
    await ref.read(preferencesProvider).resetGeneralPreferences();
  }
}

/// إعدادات الإشعارات المحلية.
class NotificationSettings {
  const NotificationSettings({
    required this.enabled,
    required this.permissionExplained,
    required this.disabledCategories,
  });

  final bool enabled;
  final bool permissionExplained;
  final Set<String> disabledCategories;

  bool isCategoryEnabled(String category) =>
      !disabledCategories.contains(category);

  NotificationSettings copyWith({
    bool? enabled,
    bool? permissionExplained,
    Set<String>? disabledCategories,
  }) {
    return NotificationSettings(
      enabled: enabled ?? this.enabled,
      permissionExplained: permissionExplained ?? this.permissionExplained,
      disabledCategories: disabledCategories ?? this.disabledCategories,
    );
  }

  static const defaults = NotificationSettings(
    enabled: false,
    permissionExplained: false,
    disabledCategories: <String>{},
  );
}

final AsyncNotifierProvider<NotificationSettingsController,
    NotificationSettings> notificationSettingsProvider = AsyncNotifierProvider<
        NotificationSettingsController, NotificationSettings>(
  NotificationSettingsController.new,
  retry: _noRetry,
);

class NotificationSettingsController
    extends AsyncNotifier<NotificationSettings> {
  @override
  Future<NotificationSettings> build() async {
    final prefs = ref.read(preferencesProvider);
    return NotificationSettings(
      enabled: await prefs.getNotificationsEnabled(),
      permissionExplained: await prefs.getNotificationPermissionExplained(),
      disabledCategories: await prefs.getDisabledNotificationCategories(),
    );
  }

  Future<void> setEnabled(bool value) async {
    final current = state.value ?? NotificationSettings.defaults;
    state = AsyncData(current.copyWith(enabled: value));
    await ref.read(preferencesProvider).setNotificationsEnabled(value);
  }

  Future<void> markPermissionExplained() async {
    final current = state.value ?? NotificationSettings.defaults;
    if (current.permissionExplained) return;
    state = AsyncData(current.copyWith(permissionExplained: true));
    await ref.read(preferencesProvider).setNotificationPermissionExplained(true);
  }

  Future<void> setCategoryEnabled(String category, bool enabled) async {
    final current = state.value ?? NotificationSettings.defaults;
    final updated = <String>{...current.disabledCategories};
    if (enabled) {
      updated.remove(category);
    } else {
      updated.add(category);
    }
    state = AsyncData(current.copyWith(disabledCategories: updated));
    await ref
        .read(preferencesProvider)
        .setNotificationCategoryEnabled(category, enabled);
  }

  Future<void> reset() async {
    state = const AsyncData(NotificationSettings.defaults);
    final prefs = ref.read(preferencesProvider);
    await prefs.setNotificationsEnabled(false);
    await prefs.setNotificationPermissionExplained(false);
    await prefs.setDisabledNotificationCategories(<String>{});
  }
}

/// لا إعادة محاولة تلقائية للمزوّدات التي تحفظ حالة أو تكتب في قاعدة البيانات.
Duration? _noRetry(int retryCount, Object error) => null;
