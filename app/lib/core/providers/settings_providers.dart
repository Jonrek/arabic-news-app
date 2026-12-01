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

/// لا إعادة محاولة تلقائية للمزوّدات التي تحفظ حالة أو تكتب في قاعدة البيانات.
Duration? _noRetry(int retryCount, Object error) => null;
