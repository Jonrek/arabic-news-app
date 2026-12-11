import 'dart:io';

import 'package:arabic_news/core/diagnostics/diagnostic_event.dart';
import 'package:arabic_news/core/diagnostics/diagnostics_providers.dart';
import 'package:arabic_news/core/theme/app_colors.dart';
import 'package:arabic_news/core/utils/date_formatter.dart';
import 'package:arabic_news/features/sync/application/connection_status_controller.dart';
import 'package:arabic_news/features/sync/application/sync_controller.dart';
import 'package:arabic_news/features/sync/domain/connection_state.dart'
    as domain;
import 'package:arabic_news/shared/presentation/responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// صفحة تشخيص للاتصال والخادم والمزامنة. تعرض تفاصيل تقنية للمستخدم
/// الواعي، بينما يبقى المؤشر في الشريط مختصراً.
class DiagnosticsScreen extends ConsumerStatefulWidget {
  const DiagnosticsScreen({super.key});

  @override
  ConsumerState<DiagnosticsScreen> createState() => _DiagnosticsScreenState();
}

class _DiagnosticsScreenState extends ConsumerState<DiagnosticsScreen> {
  bool _checking = false;
  bool _exporting = false;

  @override
  Widget build(BuildContext context) {
    final connection = ref.watch(connectionStatusProvider).value;
    final sync = ref.watch(syncProvider).value;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/settings'),
        ),
        title: const Text('تشخيص الاتصال والمزامنة'),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.of(context) == ScreenSize.compact ? 16 : 24,
          vertical: 16,
        ),
        children: <Widget>[
          _Section(
            title: 'حالة الاتصال والخادم',
            icon: Icons.monitor_heart_outlined,
            children: <Widget>[
              if (connection == null)
                const ListTile(title: Text('جارٍ التحميل…'))
              else
                ..._connectionTiles(context, connection),
            ],
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'آخر مزامنة',
            icon: Icons.sync_outlined,
            children: _syncTiles(context, sync),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'إجراءات',
            icon: Icons.build_outlined,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.network_check_outlined),
                title: const Text('فحص الاتصال الآن'),
                subtitle: const Text(
                  'يفحص meta.json فعلياً، ثم يختبر كتابة وقراءة آمنة في التخزين المحلي.',
                ),
                trailing: _checking
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_left),
                onTap: _checking ? null : _runFullCheck,
              ),
              ListTile(
                leading: const Icon(Icons.ios_share_outlined),
                title: const Text('تصدير سجل الأخطاء'),
                subtitle: const Text(
                  'يفتح مشاركة النظام فقط بعد تأكيدك. السجل يُحفظ محلياً ولا يُرسل تلقائياً.',
                ),
                trailing: _exporting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_left),
                onTap: _exporting ? null : _exportLogs,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'هذه الصفحة للتشخيص فقط. التطبيق يبقى قادراً على عرض الأخبار المحلية '
              'حتى عند تعذّر الوصول إلى الخادم.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _connectionTiles(
    BuildContext context,
    domain.ConnectionState state,
  ) {
    final color = _statusColor(context, state.status);
    final theme = Theme.of(context);
    return <Widget>[
      ListTile(
        leading: Icon(Icons.circle, size: 12, color: color),
        title: Text(
          state.status.labelAr,
          style: theme.textTheme.titleSmall?.copyWith(color: color),
        ),
        subtitle: Text(state.messageAr),
      ),
      if (state.detailAr.isNotEmpty && state.detailAr != state.messageAr)
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('تفصيل الفحص'),
          subtitle: Text(state.detailAr),
        ),
      if (state.responseTimeMs != null)
        _valueTile(
          'زمن استجابة meta.json',
          '${state.responseTimeMs} مللي ثانية',
        ),
      if (state.serverLastUpdated != null)
        _valueTile(
          'آخر تحديث على الخادم',
          formatDateTimeArabic(state.serverLastUpdated!),
        ),
      if (state.runStatus != null)
        _valueTile('حالة آخر تشغيل سحابي', state.runStatus!.wireValue),
      if (state.failedSources > 0)
        _valueTile('مصادر فشلت في آخر تشغيل', '${state.failedSources}'),
      if (state.consecutiveFailures > 0)
        _valueTile('محاولات فاشلة متتالية', '${state.consecutiveFailures}'),
      _valueTile(
        'آخر فحص',
        state.lastChecked == null
            ? 'لم يتم بعد'
            : formatSyncTime(state.lastChecked!),
      ),
      _valueTile(
        'آخر نجاح للخادم',
        state.lastSuccess == null
            ? 'لا يوجد بعد'
            : formatSyncTime(state.lastSuccess!),
      ),
    ];
  }

  List<Widget> _syncTiles(BuildContext context, SyncState? sync) {
    if (sync == null) {
      return const <Widget>[ListTile(title: Text('جارٍ التحميل…'))];
    }
    final color = switch (sync.status) {
      SyncStatus.success => AppColors.success,
      SyncStatus.partial => AppColors.mediumImportance,
      SyncStatus.failed => AppColors.stale,
      SyncStatus.running => Theme.of(context).colorScheme.primary,
      SyncStatus.idle => Theme.of(context).colorScheme.outline,
    };
    final tiles = <Widget>[
      ListTile(
        leading: Icon(Icons.circle, size: 12, color: color),
        title: Text(sync.message.isEmpty ? 'لا رسالة' : sync.message),
        subtitle: Text(
          sync.lastSync == null
              ? 'لم تتم مزامنة بعد'
              : 'آخر مزامنة ناجحة: ${formatSyncTime(sync.lastSync!)}',
        ),
      ),
      if (sync.generatedAt != null)
        _valueTile(
          'وقت توليد البيانات على الخادم',
          formatDateTimeArabic(sync.generatedAt!),
        ),
      _valueTile(
        'كُتب في آخر مزامنة',
        'أخبار ${sync.articlesWritten} · منشورات ${sync.postsWritten} · مصادر ${sync.sourcesWritten}',
      ),
    ];
    if (sync.endpointErrors.isNotEmpty) {
      tiles.add(
        const ListTile(
          leading: Icon(Icons.error_outline),
          title: Text('ملفات لم تكتمل'),
        ),
      );
      for (final entry in sync.endpointErrors.entries) {
        tiles.add(
          ListTile(
            contentPadding: const EdgeInsetsDirectional.only(
              start: 56,
              end: 16,
            ),
            dense: true,
            title: Text(entry.key),
            subtitle: Text(entry.value),
          ),
        );
      }
    }
    if (sync.lastFailure != null) {
      final failure = sync.lastFailure!;
      tiles.add(
        ListTile(
          leading: const Icon(Icons.report_outlined),
          title: Text(failure.category.labelAr),
          subtitle: Text('المرحلة: ${failure.stage.wireValue}'),
        ),
      );
    }
    return tiles;
  }

  Widget _valueTile(String title, String value) {
    return ListTile(title: Text(title), subtitle: Text(value), dense: true);
  }

  Color _statusColor(BuildContext context, domain.ConnectionStatus status) {
    return switch (status) {
      domain.ConnectionStatus.online => AppColors.success,
      domain.ConnectionStatus.partial => AppColors.mediumImportance,
      domain.ConnectionStatus.offline => AppColors.stale,
      domain.ConnectionStatus.serverError => AppColors.accent,
      domain.ConnectionStatus.dataError => AppColors.accent,
      domain.ConnectionStatus.storageError => AppColors.stale,
      domain.ConnectionStatus.checking => Theme.of(context).colorScheme.primary,
      domain.ConnectionStatus.unconfigured => Theme.of(
        context,
      ).colorScheme.outline,
    };
  }

  Future<void> _runFullCheck() async {
    setState(() => _checking = true);
    try {
      await ref
          .read(connectionStatusProvider.notifier)
          .checkNow(fullCheck: true);
      if (!mounted) return;
      final state = ref.read(connectionStatusProvider).value;
      final logger = ref.read(diagnosticsLoggerProvider);
      logger.info(
        category: DiagnosticCategory.lifecycle,
        stage: DiagnosticStage.fullCheck,
        message: 'فحص شامل من صفحة التشخيص',
        serverStatus: state?.status.name,
      );
      await logger.flush();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state?.messageAr ?? 'اكتمل الفحص.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _exportLogs() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تصدير سجل التشخيص'),
        content: const Text(
          'سيُفتح مربع مشاركة النظام لملف السجل المحلي. '
          'السجل منقّح من الروابط الحساسة والمفاتيح والرموز، ولا يُرسل إلى أي خادم من طرفنا.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('مشاركة'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _exporting = true);
    try {
      final logger = ref.read(diagnosticsLoggerProvider);
      logger.info(
        category: DiagnosticCategory.lifecycle,
        stage: DiagnosticStage.exportLogs,
        message: 'طلب تصدير سجل التشخيص',
      );
      await logger.flush();

      final lines = await ref.read(diagnosticsLogSinkProvider).readLines();
      if (lines.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('لا يوجد سجل أخطاء بعد.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      final directory = await getTemporaryDirectory();
      final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(
        RegExp(r'[:.]'),
        '-',
      );
      final file = File(
        '${directory.path}${Platform.pathSeparator}'
        'arabic-news-diagnostics-$stamp.jsonl',
      );
      await file.writeAsString(lines.join('\n'), flush: true);
      await Share.shareXFiles(<XFile>[
        XFile(file.path),
      ], subject: 'سجل تشخيص تطبيق أخبار');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذّر تصدير السجل. حاول مرة أخرى.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }
}

class _Section extends StatelessWidget {
  const _Section({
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
