import 'package:arabic_news/core/notifications/fcm_service.dart';
import 'package:arabic_news/core/theme/app_colors.dart';
import 'package:arabic_news/features/notifications/application/notifications_controller.dart';
import 'package:arabic_news/features/sync/application/connection_status_controller.dart';
import 'package:arabic_news/features/sync/application/sync_controller.dart';
import 'package:arabic_news/features/sync/domain/connection_state.dart'
    as domain;
import 'package:arabic_news/shared/presentation/responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

const List<String> _titles = <String>[
  'الأخبار',
  'محليات',
  'الاجتماعية',
  'البحث',
  'المحفوظات',
];

const List<IconData> _icons = <IconData>[
  Icons.newspaper_outlined,
  Icons.location_on_outlined,
  Icons.forum_outlined,
  Icons.search_outlined,
  Icons.bookmark_border_outlined,
];

const List<IconData> _selectedIcons = <IconData>[
  Icons.newspaper,
  Icons.location_on,
  Icons.forum,
  Icons.search,
  Icons.bookmark,
];

/// هيكل التطبيق: شريط عربي، تنقّل سفلي على الهاتف وجانبي على الشاشات الكبيرة.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  bool _autoSyncRequested = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // احتياط لسباق التهيئة: إذا اكتمل تحميل `syncProvider` إلى idle قبل
    // تسجيل المستمع، فلن تُطلق القيمة الحالية، وقد لا تبدأ المزامنة الأولية.
    // هذا الفحص بعد أول إطار يضمن بدءها في تلك الحالة فقط.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final value = ref.read(syncProvider).value;
      if (!_autoSyncRequested &&
          value != null &&
          value.isConfigured &&
          value.status == SyncStatus.idle) {
        _autoSyncRequested = true;
        ref.read(syncProvider.notifier).syncNow();
      }
    });
    // لا تبدأ الفحص قبل اكتمال بناء مزوّد الحالة، وإلا قرأ حالة فارغة.
    _startConnectionChecks();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // فحص محدود عند الاستئناف فقط، دون فحص متكرر في الخلفية.
    if (state == AppLifecycleState.resumed) {
      ref.read(connectionStatusProvider.notifier).checkNow();
    }
  }

  /// ينتظر اكتمال بناء مزوّد حالة الاتصال ثم يبدأ الفحص الأول والجدولة.
  Future<void> _startConnectionChecks() async {
    try {
      await ref.read(connectionStatusProvider.future);
    } catch (_) {
      return;
    }
    if (!mounted) return;
    ref.read(connectionStatusProvider.notifier).start();
  }

  void _goBranch(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(fcmBootstrapProvider);
    ref.listen<AsyncValue<SyncState>>(syncProvider, (previous, next) {
      final prev = previous?.value;
      final value = next.value;
      if (value == null || !mounted) return;
      // مزامنة أولى تلقائية عند أول تشغيل: لا نترك المستخدم أمام شاشة فارغة.
      // تحدث مرة واحدة فقط، وتُتجاهل بهدوء إذا لم يُضبط عنوان البيانات.
      if (!_autoSyncRequested &&
          value.isConfigured &&
          value.status == SyncStatus.idle) {
        _autoSyncRequested = true;
        Future<void>.microtask(() => ref.read(syncProvider.notifier).syncNow());
      }
      if (prev?.status == value.status &&
          prev?.message == value.message &&
          prev?.lastSync == value.lastSync) {
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      if (value.status == SyncStatus.success && value.message.isNotEmpty) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(value.message),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      } else if (value.status == SyncStatus.partial) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(value.message),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'إعادة المحاولة',
              onPressed: () => ref.read(syncProvider.notifier).syncNow(),
            ),
          ),
        );
      } else if (value.status == SyncStatus.failed) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(value.message),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(days: 1),
            action: SnackBarAction(
              label: 'إعادة المحاولة',
              onPressed: () => ref.read(syncProvider.notifier).syncNow(),
            ),
          ),
        );
      }
    });

    final index = widget.navigationShell.currentIndex;
    final wide = Responsive.of(context) == ScreenSize.expanded;
    final sync = ref.watch(syncProvider).value;
    final connection = ref.watch(connectionStatusProvider).value;
    final running = sync?.status == SyncStatus.running;
    final unreadNotifications =
        ref
            .watch(notificationsProvider)
            .value
            ?.where((item) => !item.isRead)
            .length ??
        0;

    final appBar = AppBar(
      title: Text(_titles[index]),
      actions: <Widget>[
        if (connection != null && _showsConnectionIndicator(connection))
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _ConnectionIndicator(connection: connection),
          ),
        IconButton(
          tooltip: 'الإشعارات',
          icon: Badge(
            isLabelVisible: unreadNotifications > 0,
            label: Text(
              unreadNotifications > 99 ? '99+' : '$unreadNotifications',
            ),
            child: const Icon(Icons.notifications_outlined),
          ),
          onPressed: () => context.push('/notifications'),
        ),
        IconButton(
          tooltip: 'مزامنة الآن',
          icon: running
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.sync),
          onPressed: running
              ? null
              : () => ref.read(syncProvider.notifier).syncNow(),
        ),
        IconButton(
          tooltip: 'الإعدادات',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => context.go('/settings'),
        ),
      ],
    );

    final body = Column(
      children: <Widget>[
        if (sync != null && sync.status != SyncStatus.idle)
          _SyncStrip(state: sync),
        Expanded(child: widget.navigationShell),
      ],
    );

    if (wide) {
      return Scaffold(
        appBar: appBar,
        body: SafeArea(
          child: Row(
            children: <Widget>[
              NavigationRail(
                selectedIndex: index,
                onDestinationSelected: _goBranch,
                labelType: NavigationRailLabelType.all,
                leading: IconButton(
                  tooltip: 'الإعدادات',
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => context.go('/settings'),
                ),
                destinations: <NavigationRailDestination>[
                  for (var i = 0; i < _titles.length; i++)
                    NavigationRailDestination(
                      icon: Icon(_icons[i]),
                      selectedIcon: Icon(_selectedIcons[i]),
                      label: Text(_titles[i]),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: appBar,
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: _goBranch,
        destinations: <NavigationDestination>[
          for (var i = 0; i < _titles.length; i++)
            NavigationDestination(
              icon: Icon(_icons[i]),
              selectedIcon: Icon(_selectedIcons[i]),
              label: _titles[i],
            ),
        ],
      ),
    );
  }
}

class _SyncStrip extends StatelessWidget {
  const _SyncStrip({required this.state});

  final SyncState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (state.status) {
      SyncStatus.success => AppColors.success,
      SyncStatus.partial => AppColors.mediumImportance,
      SyncStatus.failed => AppColors.stale,
      SyncStatus.running => theme.colorScheme.primary,
      SyncStatus.idle => theme.colorScheme.outline,
    };
    final text = state.message;
    if (text.trim().isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: color.withValues(
        alpha: theme.brightness == Brightness.dark ? 0.2 : 0.1,
      ),
      child: Text(
        text,
        style: theme.textTheme.labelSmall?.copyWith(color: color),
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// إظهار المؤشر فقط عند وجود ما يستحق التنبيه، لا في الحالة الطبيعية.
bool _showsConnectionIndicator(domain.ConnectionState connection) {
  return connection.status != domain.ConnectionStatus.online &&
      connection.status != domain.ConnectionStatus.checking;
}

/// مؤشر مختصر بلا تفاصيل تقنية؛ يفتح صفحة التشخيص عند الضغط.
class _ConnectionIndicator extends StatelessWidget {
  const _ConnectionIndicator({required this.connection});

  final domain.ConnectionState connection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (connection.status) {
      domain.ConnectionStatus.partial => AppColors.mediumImportance,
      domain.ConnectionStatus.offline => AppColors.stale,
      domain.ConnectionStatus.serverError => AppColors.highImportance,
      domain.ConnectionStatus.dataError => AppColors.highImportance,
      domain.ConnectionStatus.storageError => AppColors.highImportance,
      domain.ConnectionStatus.unconfigured => theme.colorScheme.outline,
      domain.ConnectionStatus.online => AppColors.success,
      domain.ConnectionStatus.checking => theme.colorScheme.primary,
    };
    final label = connection.status == domain.ConnectionStatus.checking
        ? '…'
        : connection.status.labelAr;
    return Tooltip(
      message: 'حالة الاتصال والخادم',
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => context.push('/settings/diagnostics'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.22 : 0.12,
            ),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.circle, size: 8, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
