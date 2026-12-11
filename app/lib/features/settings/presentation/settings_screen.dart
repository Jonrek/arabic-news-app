import 'package:arabic_news/core/notifications/fcm_service.dart';
import 'package:arabic_news/core/providers/settings_providers.dart';
import 'package:arabic_news/core/theme/app_colors.dart';
import 'package:arabic_news/core/utils/date_formatter.dart';
import 'package:arabic_news/features/config/application/config_providers.dart';
import 'package:arabic_news/features/location/application/location_controller.dart';
import 'package:arabic_news/features/market/domain/market_rates.dart';
import 'package:arabic_news/features/sync/application/sync_controller.dart';
import 'package:arabic_news/shared/presentation/responsive.dart';
import 'package:arabic_news/shared/providers/database_providers.dart';
import 'package:firebase_messaging/firebase_messaging.dart'
    show AuthorizationStatus;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).value;
    final sync = ref.watch(syncProvider).value;
    final config = ref.watch(appConfigProvider).value;
    final location = ref.watch(locationProvider).value;
    final notifications =
        ref.watch(notificationSettingsProvider).value ??
        NotificationSettings.defaults;
    final categories = config?.categories ?? const <String>[];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/news'),
        ),
        title: const Text(
          '\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a',
        ),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.of(context) == ScreenSize.compact ? 16 : 24,
          vertical: 16,
        ),
        children: <Widget>[
          _SettingsSection(
            title: '\u0627\u0644\u0645\u0638\u0647\u0631',
            icon: Icons.palette_outlined,
            children: <Widget>[
              _ThemeSelector(
                current: ref.watch(themeModeProvider).value ?? ThemeMode.system,
                onSelect: (mode) =>
                    ref.read(themeModeProvider.notifier).set(mode),
              ),
            ],
          ),
          _SettingsSection(
            title: '\u0627\u0644\u0642\u0631\u0627\u0621\u0629',
            icon: Icons.article_outlined,
            children: <Widget>[
              SwitchListTile(
                title: const Text(
                  '\u062a\u0648\u0641\u064a\u0631 \u0627\u0644\u0628\u064a\u0627\u0646\u0627\u062a',
                ),
                subtitle: const Text(
                  '\u0625\u062e\u0641\u0627\u0621 \u0627\u0644\u0635\u0648\u0631 \u0648\u062a\u0642\u0644\u064a\u0644 \u062c\u0648\u062f\u0629 \u0645\u0627 \u064a\u064f\u062d\u0645\u064e\u0651\u0644',
                ),
                value: settings?.dataSaving ?? false,
                onChanged: (value) =>
                    ref.read(settingsProvider.notifier).setDataSaving(value),
              ),
              SwitchListTile(
                title: const Text(
                  '\u0642\u0633\u0645 \u0627\u0644\u0645\u0646\u0634\u0648\u0631\u0627\u062a \u0627\u0644\u0639\u0627\u0645\u0629',
                ),
                subtitle: const Text(
                  '\u0625\u0638\u0647\u0627\u0631 \u062a\u0628\u0648\u064a\u0628 \u0627\u0644\u0627\u062c\u062a\u0645\u0627\u0639\u064a\u0629',
                ),
                value: settings?.socialEnabled ?? true,
                onChanged: (value) =>
                    ref.read(settingsProvider.notifier).setSocialEnabled(value),
              ),
              SwitchListTile(
                title: const Text(
                  '\u0627\u0644\u062a\u062e\u0635\u064a\u0635 \u0627\u0644\u0645\u062d\u0644\u064a',
                ),
                subtitle: const Text(
                  '\u0625\u0639\u0627\u062f\u0629 \u062a\u0631\u062a\u064a\u0628 \u0627\u0644\u0623\u062e\u0628\u0627\u0631 \u062d\u0633\u0628 \u0627\u0647\u062a\u0645\u0627\u0645\u0627\u062a\u0643 \u0645\u062d\u0644\u064a\u0627\u064b',
                ),
                value: settings?.personalizationEnabled ?? true,
                onChanged: (value) => ref
                    .read(settingsProvider.notifier)
                    .setPersonalizationEnabled(value),
              ),
              ListTile(
                leading: const Icon(Icons.thumb_up_alt_outlined),
                title: const Text('مسح الإعجابات وعدم الإعجاب'),
                subtitle: const Text(
                  'يحذف تقييمات الأخبار المحلية ويعيد ضبط تأثيرها',
                ),
                onTap: () async {
                  await ref
                      .read(interestsDaoProvider)
                      .clearAllReactionsAndSignals();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم مسح تقييمات الأخبار المحلية.'),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.category_outlined),
                title: const Text(
                  '\u0625\u062f\u0627\u0631\u0629 \u0627\u0644\u0645\u0635\u0627\u062f\u0631 \u0648\u0627\u0644\u0627\u0647\u062a\u0645\u0627\u0645\u0627\u062a',
                ),
                subtitle: const Text(
                  '\u0643\u0644\u0645\u0627\u062a \u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629\u060c \u0627\u0644\u0645\u0635\u0627\u062f\u0631\u060c \u0648\u0627\u0644\u0645\u0648\u0627\u0636\u064a\u0639 \u0627\u0644\u0645\u0633\u062a\u0628\u0639\u062f\u0629',
                ),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => context.push('/settings/sources'),
              ),
            ],
          ),
          _SettingsSection(
            title: '\u0627\u0644\u0645\u0648\u0642\u0639',
            icon: Icons.place_outlined,
            children: <Widget>[
              SwitchListTile(
                title: const Text(
                  '\u062a\u0641\u0639\u064a\u0644 \u0627\u0644\u0645\u062d\u0644\u064a\u0627\u062a',
                ),
                subtitle: const Text(
                  '\u064a\u0633\u062a\u062e\u062f\u0645 \u0645\u0648\u0642\u0639 \u062c\u0647\u0627\u0632\u0643 \u0644\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u062f\u0648\u0644\u0629 \u0648\u0639\u0631\u0636 \u062a\u0628\u0648\u064a\u0628 \u0645\u062d\u0644\u064a\u0627\u062a. \u0644\u0627 \u062a\u064f\u0631\u0633\u0644 \u0627\u0644\u0625\u062d\u062f\u0627\u062b\u064a\u0627\u062a \u0644\u0644\u0633\u062d\u0627\u0628\u0629.',
                ),
                value: location?.enabled ?? true,
                onChanged: (value) =>
                    ref.read(locationProvider.notifier).setEnabled(value),
              ),
              ListTile(
                leading: const Icon(Icons.my_location_outlined),
                title: const Text(
                  '\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0648\u0642\u0639 \u0645\u0646 \u0627\u0644\u062c\u0647\u0627\u0632',
                ),
                subtitle: Text(
                  location?.hasRegion ?? false
                      ? '\u0627\u0644\u062f\u0648\u0644\u0629: ${location!.countryCode}${(location.city ?? '').isNotEmpty ? ' \u2014 ${location.city}' : ''}'
                      : '\u0644\u0645 \u064a\u064f\u062d\u062f\u0651\u064e\u062f \u0645\u0648\u0642\u0639 \u0628\u0639\u062f',
                ),
                trailing: location?.updating ?? false
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_left),
                onTap: (location?.updating ?? false)
                    ? null
                    : () => ref
                          .read(locationProvider.notifier)
                          .detectFromDevice(),
              ),
              ListTile(
                leading: const Icon(Icons.edit_location_alt_outlined),
                title: const Text(
                  '\u0627\u062e\u062a\u064a\u0627\u0631 \u0627\u0644\u0645\u0646\u0637\u0642\u0629 \u064a\u062f\u0648\u064a\u0627\u064b',
                ),
                subtitle: const Text(
                  '\u0628\u062f\u064a\u0644 \u0639\u0646\u062f \u0631\u0641\u0636 \u0625\u0630\u0646 \u0627\u0644\u0645\u0648\u0642\u0639 \u0623\u0648 \u062a\u0639\u0630\u0651\u0631 \u062a\u062d\u062f\u064a\u062f\u0647',
                ),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => _showManualRegionDialog(context, ref, location),
              ),
              if (location?.hasRegion ?? false)
                ListTile(
                  leading: const Icon(Icons.location_off_outlined),
                  title: const Text(
                    '\u0645\u0633\u062d \u0645\u0648\u0642\u0639 \u0627\u0644\u062c\u0647\u0627\u0632',
                  ),
                  onTap: () =>
                      ref.read(locationProvider.notifier).clearDeviceRegion(),
                ),
            ],
          ),
          _SettingsSection(
            title: 'الإشعارات',
            icon: Icons.notifications_active_outlined,
            children: <Widget>[
              SwitchListTile(
                title: const Text('تفعيل الإشعارات'),
                subtitle: const Text(
                  'تنبيهات الأخبار العاجلة والتصنيفات التي تختارها. تُحفظ محلياً في مركز الإشعارات.',
                ),
                value: notifications.enabled,
                onChanged: (value) => _setNotificationsEnabled(value),
              ),
              ListTile(
                leading: const Icon(Icons.tune_outlined),
                title: const Text('تصنيفات الإشعارات'),
                subtitle: Text(
                  categories.isEmpty
                      ? 'لا توجد تصنيفات متاحة بعد'
                      : categories
                            .where(notifications.isCategoryEnabled)
                            .join('، '),
                ),
                trailing: const Icon(Icons.chevron_left),
                enabled: categories.isNotEmpty,
                onTap: categories.isEmpty
                    ? null
                    : () => _chooseNotificationCategories(categories),
              ),
              ListTile(
                leading: const Icon(Icons.history),
                title: const Text('مركز الإشعارات'),
                subtitle: const Text('عرض كل الإشعارات السابقة وحالة القراءة'),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => context.push('/notifications'),
              ),
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('التسليم الفوري'),
                subtitle: Text(
                  'يستخدم Firebase Cloud Messaging على Android عند منح إذن النظام. لا يُطلب الإذن تلقائياً عند أول تشغيل، ويمكن مراجعة الإشعارات محلياً من المركز.',
                ),
              ),
            ],
          ),
          _SettingsSection(
            title: '\u0627\u0644\u0645\u0632\u0627\u0645\u0646\u0629',
            icon: Icons.sync_outlined,
            children: <Widget>[
              _SyncInfo(state: sync),
              if (sync != null && sync.hasErrors)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text(
                    '\u0645\u0644\u0641\u0627\u062a \u062a\u0639\u0630\u0651\u0631 \u062a\u062d\u062f\u064a\u062b\u0647\u0627: ${sync.endpointErrors.keys.join('\u060c ')}',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ListTile(
                leading: const Icon(Icons.refresh),
                title: const Text(
                  '\u0645\u0632\u0627\u0645\u0646\u0629 \u0627\u0644\u0622\u0646',
                ),
                onTap: sync?.isConfigured ?? false
                    ? () => ref.read(syncProvider.notifier).syncNow()
                    : null,
              ),
              ListTile(
                leading: const Icon(Icons.monitor_heart_outlined),
                title: const Text('تشخيص الاتصال والمزامنة'),
                subtitle: const Text(
                  'فحص الخادم وكتابة/قراءة قاعدة البيانات وتصدير سجل الأخطاء',
                ),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => context.push('/settings/diagnostics'),
              ),
            ],
          ),
          const _SettingsSection(
            title: '\u0627\u0644\u062e\u0635\u0648\u0635\u064a\u0629',
            icon: Icons.shield_outlined,
            children: <Widget>[
              ListTile(
                leading: Icon(
                  Icons.check_circle_outline,
                  color: AppColors.success,
                ),
                title: Text(
                  '\u0644\u0627 \u062a\u0633\u062c\u064a\u0644 \u062f\u062e\u0648\u0644',
                ),
                subtitle: Text(
                  '\u0644\u0627 \u062d\u0633\u0627\u0628\u060c \u0644\u0627 \u0628\u064a\u0627\u0646\u0627\u062a \u0634\u062e\u0635\u064a\u0629 \u0639\u0644\u0649 \u0627\u0644\u062e\u0627\u062f\u0645.',
                ),
              ),
              ListTile(
                leading: Icon(
                  Icons.check_circle_outline,
                  color: AppColors.success,
                ),
                title: Text('\u0644\u0627 \u062a\u062a\u0628\u0651\u0639'),
                subtitle: Text(
                  '\u0627\u0644\u0627\u0647\u062a\u0645\u0627\u0645\u0627\u062a \u0648\u0627\u0644\u0623\u0648\u0632\u0627\u0646 \u062a\u064f\u062d\u0633\u064e\u0628 \u0645\u062d\u0644\u064a\u0627\u064b \u0648\u0644\u0627 \u062a\u063a\u0627\u062f\u0631 \u062c\u0647\u0627\u0632\u0643.',
                ),
              ),
              ListTile(
                leading: Icon(
                  Icons.check_circle_outline,
                  color: AppColors.success,
                ),
                title: Text(
                  '\u0644\u0627 \u0625\u0639\u0644\u0627\u0646\u0627\u062a',
                ),
                subtitle: Text(
                  '\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0633\u0627\u062d\u0627\u062a \u0625\u0639\u0644\u0627\u0646\u064a\u0629 \u0645\u0641\u0639\u0651\u0644\u0629 \u0641\u064a \u0627\u0644\u062a\u0637\u0628\u064a\u0642.',
                ),
              ),
            ],
          ),
          if (config != null)
            _SettingsSection(
              title: '\u0639\u0646 \u0627\u0644\u062a\u0637\u0628\u064a\u0642',
              icon: Icons.info_outlined,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '\u0625\u0635\u062f\u0627\u0631 \u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a: ${config.configVersion}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '\u0627\u0644\u0641\u0626\u0627\u062a \u0627\u0644\u0645\u062a\u0627\u062d\u0629: ${config.categories.length}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: OutlinedButton.icon(
                onPressed: _resetAll,
                icon: const Icon(Icons.restore_outlined),
                label: const Text(
                  '\u0627\u0633\u062a\u0639\u0627\u062f\u0629 \u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a \u0627\u0644\u0627\u0641\u062a\u0631\u0627\u0636\u064a\u0629',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showManualRegionDialog(
    BuildContext context,
    WidgetRef ref,
    LocationState? location,
  ) async {
    final countryController = TextEditingController(
      text: location?.countryCode ?? '',
    );
    final cityController = TextEditingController(text: location?.city ?? '');
    String selected = (location?.countryCode ?? '').toUpperCase();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text(
            '\u0627\u062e\u062a\u064a\u0627\u0631 \u0627\u0644\u0645\u0646\u0637\u0642\u0629 \u064a\u062f\u0648\u064a\u0627\u064b',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                DropdownButtonFormField<String>(
                  initialValue: kCountryNames.containsKey(selected)
                      ? selected
                      : null,
                  decoration: const InputDecoration(
                    labelText: '\u0627\u0644\u062f\u0648\u0644\u0629',
                  ),
                  items: <DropdownMenuItem<String>>[
                    for (final e in kCountryNames.entries)
                      DropdownMenuItem<String>(
                        value: e.key,
                        child: Text('${e.value} (${e.key})'),
                      ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setDialogState(() {
                      selected = value;
                      countryController.text = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: countryController,
                  decoration: const InputDecoration(
                    labelText:
                        '\u0631\u0645\u0632 \u0627\u0644\u062f\u0648\u0644\u0629 (ISO)',
                    hintText: 'EG, SA, QA\u2026',
                  ),
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (v) =>
                      setDialogState(() => selected = v.trim().toUpperCase()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: cityController,
                  decoration: const InputDecoration(
                    labelText:
                        '\u0627\u0644\u0645\u062f\u064a\u0646\u0629 (\u0627\u062e\u062a\u064a\u0627\u0631\u064a)',
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('\u0625\u0644\u063a\u0627\u0621'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('\u062d\u0641\u0638'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    final code = countryController.text.trim().toUpperCase();
    if (code.length != 2) return;
    final city = cityController.text.trim();
    await ref
        .read(locationProvider.notifier)
        .setRegion(code, city: city.isEmpty ? null : city);
  }

  Future<void> _setNotificationsEnabled(bool value) async {
    final notifier = ref.read(notificationSettingsProvider.notifier);
    if (!value) {
      await notifier.setEnabled(false);
      await ref.read(fcmServiceProvider.notifier).syncSubscriptions();
      return;
    }
    final current =
        ref.read(notificationSettingsProvider).value ??
        NotificationSettings.defaults;
    if (!current.permissionExplained) {
      final accepted = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('قبل تفعيل الإشعارات'),
          content: const Text(
            'ستُستخدم الإشعارات لتنبيهك بالأخبار العاجلة والتصنيفات التي تختارها فقط. '
            'سجل الإشعارات يُخزَّن محلياً على جهازك، ولا نرسل بياناتك إلى أي خادم. '
            'عند الموافقة سيطلب النظام إذن الإشعارات للتسليم الفوري عبر Firebase.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('ليس الآن'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('موافق، فعّل'),
            ),
          ],
        ),
      );
      if (accepted != true || !mounted) return;
      await notifier.markPermissionExplained();
    }
    await notifier.setEnabled(true);
    final status = await ref
        .read(fcmServiceProvider.notifier)
        .requestPermissionAfterExplanation();
    if (!mounted) return;
    if (status == AuthorizationStatus.denied ||
        status == AuthorizationStatus.notDetermined) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تم حفظ تفضيل الإشعارات، لكن إذن النظام غير ممنوح حالياً. يمكن تفعيله لاحقاً من إعدادات الجهاز.',
          ),
        ),
      );
    }
  }

  Future<void> _chooseNotificationCategories(List<String> categories) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final live =
              ref.read(notificationSettingsProvider).value ??
              NotificationSettings.defaults;
          return AlertDialog(
            title: const Text('تصنيفات الإشعارات'),
            content: SizedBox(
              width: 360,
              child: ListView(
                shrinkWrap: true,
                children: <Widget>[
                  for (final category in categories)
                    SwitchListTile(
                      title: Text(category),
                      value: !live.disabledCategories.contains(category),
                      onChanged: (enabled) async {
                        await ref
                            .read(notificationSettingsProvider.notifier)
                            .setCategoryEnabled(category, enabled);
                        setDialogState(() {});
                      },
                    ),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('تم'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _resetAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          '\u0625\u0639\u0627\u062f\u0629 \u0627\u0644\u0636\u0628\u0637',
        ),
        content: const Text(
          '\u0633\u064a\u062a\u0645 \u0645\u0633\u062d \u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a \u0627\u0644\u0639\u0627\u0645\u0629 \u0648\u0627\u0644\u0633\u062c\u0644 \u0627\u0644\u0645\u0624\u0642\u062a \u0648\u0627\u0644\u0627\u0647\u062a\u0645\u0627\u0645\u0627\u062a. \u0627\u0644\u0645\u062d\u0641\u0648\u0638\u0627\u062a \u0633\u062a\u0628\u0642\u0649 \u0643\u0645\u0627 \u0647\u064a.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('\u0625\u0644\u063a\u0627\u0621'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              '\u0625\u0639\u0627\u062f\u0629 \u0627\u0644\u0636\u0628\u0637',
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(settingsProvider.notifier).reset();
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Row(
                children: <Widget>[
                  Icon(icon, size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: 10),
                  Text(title, style: theme.textTheme.titleMedium),
                ],
              ),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector({required this.current, required this.onSelect});

  final ThemeMode current;
  final void Function(ThemeMode) onSelect;

  @override
  Widget build(BuildContext context) {
    return RadioGroup<ThemeMode>(
      groupValue: current,
      onChanged: (value) {
        if (value != null) onSelect(value);
      },
      child: Column(
        children: <Widget>[
          for (final option in <(ThemeMode, String, IconData)>[
            (
              ThemeMode.system,
              '\u062d\u0633\u0628 \u0627\u0644\u0646\u0638\u0627\u0645',
              Icons.brightness_auto_outlined,
            ),
            (
              ThemeMode.light,
              '\u0646\u0647\u0627\u0631\u064a',
              Icons.light_mode_outlined,
            ),
            (
              ThemeMode.dark,
              '\u0644\u064a\u0644\u064a',
              Icons.dark_mode_outlined,
            ),
          ])
            RadioListTile<ThemeMode>(
              title: Text(option.$2),
              secondary: Icon(option.$3),
              value: option.$1,
            ),
        ],
      ),
    );
  }
}

class _SyncInfo extends StatelessWidget {
  const _SyncInfo({required this.state});

  final SyncState? state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    if (s == null) {
      return const ListTile(
        title: Text('\u0627\u0644\u062d\u0627\u0644\u0629'),
        subtitle: Text(
          '\u062c\u0627\u0631\u0650 \u0627\u0644\u062a\u062d\u0645\u064a\u0644\u2026',
        ),
      );
    }
    final color = switch (s.status) {
      SyncStatus.success => AppColors.success,
      SyncStatus.partial => AppColors.mediumImportance,
      SyncStatus.failed => AppColors.stale,
      SyncStatus.running => Theme.of(context).colorScheme.primary,
      SyncStatus.idle => Theme.of(context).colorScheme.outline,
    };
    return ListTile(
      leading: Icon(Icons.circle, size: 12, color: color),
      title: Text(s.message),
      subtitle: Text(
        s.lastSync == null
            ? '\u0644\u0645 \u062a\u062a\u0645 \u0645\u0632\u0627\u0645\u0646\u0629 \u0628\u0639\u062f'
            : '\u0622\u062e\u0631 \u0645\u0632\u0627\u0645\u0646\u0629: ${formatSyncTime(s.lastSync!)}',
      ),
    );
  }
}
