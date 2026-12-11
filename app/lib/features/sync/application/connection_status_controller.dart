/// فحص دوري محدود لصحة الخادم: منع تزامن، مهلة، إلغاء، وتباعد أسّي.
library;

import 'dart:async';

import 'package:arabic_news/core/diagnostics/diagnostic_event.dart';
import 'package:arabic_news/core/diagnostics/diagnostics_providers.dart';
import 'package:arabic_news/core/diagnostics/sync_failure.dart';
import 'package:arabic_news/core/providers/core_providers.dart';
import 'package:arabic_news/features/sync/data/server_health_service.dart';
import 'package:arabic_news/features/sync/domain/connection_state.dart';
import 'package:arabic_news/features/sync/domain/server_health.dart';
import 'package:arabic_news/shared/models/meta_info.dart';
import 'package:arabic_news/shared/providers/database_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Duration? _noRetry(int retryCount, Object error) => null;

/// الفاصل الأساسي قابل للضبط داخلياً (وليس في واجهة المستخدم).
final Provider<Duration> serverCheckIntervalProvider = Provider<Duration>(
  (ref) => const Duration(minutes: 10),
);

/// سقف التباعد الأسّي عند تعذّر الوصول.
final Provider<Duration> serverCheckMaxBackoffProvider = Provider<Duration>(
  (ref) => const Duration(hours: 1),
);

/// مهلة إضافية حول الفحص كله حتى لو تجاوز عميل HTTP مهلة الطلب.
final Provider<Duration> serverCheckTimeoutProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 20),
);

final Provider<ServerHealthService> serverHealthServiceProvider =
    Provider<ServerHealthService>((ref) {
      return ServerHealthService(
        client: ref.watch(httpClientProvider),
        endpoints: ref.watch(apiEndpointsProvider),
      );
    });

final AsyncNotifierProvider<ConnectionStatusController, ConnectionState>
connectionStatusProvider =
    AsyncNotifierProvider<ConnectionStatusController, ConnectionState>(
      ConnectionStatusController.new,
      retry: _noRetry,
    );

class ConnectionStatusController extends AsyncNotifier<ConnectionState> {
  bool _started = false;
  bool _inFlight = false;
  bool _disposed = false;
  int _failures = 0;
  Timer? _timer;

  @override
  Future<ConnectionState> build() async {
    ref.onDispose(_teardown);
    final prefs = ref.read(preferencesProvider);
    final lastChecked = await prefs.getLastServerCheck();
    final lastSuccess = await prefs.getLastServerSuccess();
    final configured = ref.read(apiEndpointsProvider).isConfigured;
    return ConnectionState(
      status: configured
          ? ConnectionStatus.checking
          : ConnectionStatus.unconfigured,
      lastChecked: lastChecked,
      lastSuccess: lastSuccess,
      messageAr: configured
          ? 'جارٍ فحص الاتصال…'
          : 'عنوان خادم البيانات غير مضبوط.',
    );
  }

  /// يبدأ الفحص الأول ثم يجدول الفحوص الدورية المحدودة.
  void start() {
    if (_started || _disposed) return;
    _started = true;
    unawaited(checkNow());
  }

  Future<void> checkNow({bool fullCheck = false}) async {
    if (_inFlight || _disposed) return;
    final current = state.value;
    if (current == null) return;

    _inFlight = true;
    state = AsyncData(
      current.copyWith(
        status: ConnectionStatus.checking,
        messageAr: 'جارٍ فحص الاتصال…',
      ),
    );

    final logger = ref.read(diagnosticsLoggerProvider);
    final stopwatch = Stopwatch()..start();

    try {
      final service = ref.read(serverHealthServiceProvider);
      final timeout = ref.read(serverCheckTimeoutProvider);
      final health = await service.check().timeout(timeout);

      DatabaseProbeResult? probe;
      if (fullCheck) {
        probe = await const DatabaseProbe().run(ref.read(databaseProvider));
      }

      final now = DateTime.now().toUtc();
      final mapped = _map(
        health: health,
        probe: probe,
        previous: current,
        now: now,
      );
      final prefs = ref.read(preferencesProvider);
      await prefs.setLastServerCheck(now);
      if (mapped.lastSuccess != null) {
        await prefs.setLastServerSuccess(mapped.lastSuccess!);
      }
      if (!ref.mounted) return;
      state = AsyncData(mapped);

      final success =
          mapped.status == ConnectionStatus.online ||
          mapped.status == ConnectionStatus.partial;
      if (success) {
        logger.info(
          category: DiagnosticCategory.lifecycle,
          stage: DiagnosticStage.serverCheck,
          message: 'فحص الخادم: ${health.status.name}',
          endpoint: 'meta.json',
          durationMs: stopwatch.elapsedMilliseconds,
          httpStatus: health.httpStatus,
          serverStatus: mapped.status.name,
          networkStatus: health.status == ServerHealthStatus.offline
              ? 'offline'
              : 'reachable',
          extra: <String, Object?>{
            'response_time_ms': health.responseTimeMs,
            'run_status': health.runStatus?.wireValue,
            'failed_sources': health.failedSources,
          },
        );
      } else {
        final failure = mapped.failure;
        logger.error(
          category: failure?.category ?? DiagnosticCategory.unexpected,
          stage: DiagnosticStage.serverCheck,
          message: failure?.technicalMessage ?? health.messageAr,
          endpoint: 'meta.json',
          httpStatus: health.httpStatus,
          durationMs: stopwatch.elapsedMilliseconds,
          exception: failure?.cause,
          stackTrace: null,
          extra: <String, Object?>{'server_status': mapped.status.name},
        );
      }
    } on TimeoutException catch (error, stackTrace) {
      final failure = SyncFailure(
        category: DiagnosticCategory.timeout,
        stage: DiagnosticStage.serverCheck,
        userMessage: 'انتهت مهلة فحص الخادم.',
        technicalMessage: error.toString(),
        exceptionType: error.runtimeType.toString(),
        stackTrace: stackTrace.toString(),
      );
      _applyFailure(failure, current);
      logger.error(
        category: DiagnosticCategory.timeout,
        stage: DiagnosticStage.serverCheck,
        message: failure.technicalMessage,
        exception: error,
        stackTrace: stackTrace,
        endpoint: 'meta.json',
      );
    } catch (error, stackTrace) {
      final failure = SyncFailure.fromError(
        error,
        stage: DiagnosticStage.serverCheck,
        endpoint: 'meta.json',
        stackTrace: stackTrace,
      );
      _applyFailure(failure, current);
      logger.error(
        category: failure.category,
        stage: DiagnosticStage.serverCheck,
        message: failure.technicalMessage,
        exception: error,
        stackTrace: stackTrace,
        endpoint: 'meta.json',
      );
    } finally {
      stopwatch.stop();
      _inFlight = false;
      _scheduleNext();
    }
  }

  void _applyFailure(SyncFailure failure, ConnectionState previous) {
    _failures++;
    if (!ref.mounted) return;
    state = AsyncData(
      ConnectionState(
        status: ConnectionStatus.offline,
        lastChecked: DateTime.now().toUtc(),
        lastSuccess: previous.lastSuccess,
        responseTimeMs: previous.responseTimeMs,
        serverLastUpdated: previous.serverLastUpdated,
        runStatus: previous.runStatus,
        failedSources: previous.failedSources,
        consecutiveFailures: _failures,
        messageAr: 'لا يمكن الوصول إلى الخادم حالياً.',
        detailAr: failure.userMessage,
        failure: failure,
      ),
    );
  }

  ConnectionState _map({
    required ServerHealthResult health,
    required DatabaseProbeResult? probe,
    required ConnectionState previous,
    required DateTime now,
  }) {
    ConnectionStatus status;
    SyncFailure? failure = health.failure;

    if (probe != null && !probe.ok) {
      status = ConnectionStatus.storageError;
      failure = SyncFailure(
        category: DiagnosticCategory.storage,
        stage: DiagnosticStage.fullCheck,
        userMessage:
            'تعذّر اختبار التخزين المحلي. سنبقى على البيانات المحفوظة.',
        technicalMessage: probe.message,
        exceptionType: 'DatabaseProbe',
      );
    } else if (health.status == ServerHealthStatus.notConfigured) {
      status = ConnectionStatus.unconfigured;
    } else if (health.status == ServerHealthStatus.ok) {
      final runStatus = health.runStatus ?? RunStatus.unknown;
      final incomplete =
          runStatus != RunStatus.success || (health.failedSources ?? 0) > 0;
      status = incomplete ? ConnectionStatus.partial : ConnectionStatus.online;
    } else if (health.status == ServerHealthStatus.offline ||
        health.status == ServerHealthStatus.timeout) {
      status = ConnectionStatus.offline;
    } else if (health.status == ServerHealthStatus.httpError) {
      status = ConnectionStatus.serverError;
    } else if (health.status == ServerHealthStatus.invalidJson ||
        health.status == ServerHealthStatus.schemaMismatch ||
        health.status == ServerHealthStatus.missingFields) {
      status = ConnectionStatus.dataError;
    } else {
      status = ConnectionStatus.serverError;
    }

    final reachable =
        status == ConnectionStatus.online || status == ConnectionStatus.partial;
    _failures = reachable ? 0 : _failures + 1;

    return ConnectionState(
      status: status,
      lastChecked: now,
      lastSuccess: reachable ? now : previous.lastSuccess,
      responseTimeMs: health.responseTimeMs ?? previous.responseTimeMs,
      serverLastUpdated: health.lastUpdatedUtc ?? previous.serverLastUpdated,
      runStatus: health.runStatus ?? previous.runStatus,
      failedSources: health.failedSources ?? previous.failedSources,
      consecutiveFailures: _failures,
      messageAr: _messageFor(status),
      detailAr: probe != null && !probe.ok ? probe.message : health.messageAr,
      failure: failure,
    );
  }

  static String _messageFor(ConnectionStatus status) {
    switch (status) {
      case ConnectionStatus.checking:
        return 'جارٍ فحص الاتصال…';
      case ConnectionStatus.online:
        return 'الخادم متصل وبياناته محدّثة.';
      case ConnectionStatus.partial:
        return 'الخادم متصل، لكن آخر تشغيل سحابي لم يكتمل.';
      case ConnectionStatus.offline:
        return 'لا يمكن الوصول إلى الخادم حالياً.';
      case ConnectionStatus.serverError:
        return 'الخادم ردّ بخطأ. قد تكون الخدمة غير متاحة مؤقتاً.';
      case ConnectionStatus.dataError:
        return 'تم الوصول إلى الخادم لكن بياناته غير صالحة.';
      case ConnectionStatus.storageError:
        return 'تعذّر اختبار التخزين المحلي بأمان.';
      case ConnectionStatus.unconfigured:
        return 'عنوان خادم البيانات غير مضبوط.';
    }
  }

  void _scheduleNext() {
    _timer?.cancel();
    if (_disposed) return;
    final configured = ref.read(apiEndpointsProvider).isConfigured;
    if (!configured) return;

    final base = ref.read(serverCheckIntervalProvider);
    final cap = ref.read(serverCheckMaxBackoffProvider);
    final exponent = _failures.clamp(0, 6);
    var delay = base * (1 << exponent);
    if (delay > cap) delay = cap;

    _timer = Timer(delay, () {
      if (!_disposed) unawaited(checkNow());
    });
  }

  void _teardown() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
  }
}
