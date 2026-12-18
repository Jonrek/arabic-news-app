/// حالة الاتصال والخادم كما تُعرض مختصرةً في الواجهة.
///
/// الفصل مقصود: شبكة/Cloudflare ≠ جلب ≠ تحليل بيانات ≠ تخزين محلي.
library;

import 'package:arabic_news/core/diagnostics/sync_failure.dart';
import 'package:arabic_news/shared/models/meta_info.dart';

enum ConnectionStatus {
  checking,
  online,
  partial,
  offline,
  serverError,
  dataError,
  storageError,
  unconfigured;

  String get labelAr {
    switch (this) {
      case ConnectionStatus.checking:
        return 'جارٍ فحص الاتصال';
      case ConnectionStatus.online:
        return 'متصل';
      case ConnectionStatus.partial:
        return 'اتصال جزئي';
      case ConnectionStatus.offline:
        return 'غير متصل';
      case ConnectionStatus.serverError:
        return 'خطأ في الخادم';
      case ConnectionStatus.dataError:
        return 'خطأ في معالجة البيانات';
      case ConnectionStatus.storageError:
        return 'خطأ في التخزين المحلي';
      case ConnectionStatus.unconfigured:
        return 'الخادم غير مضبوط';
    }
  }
}

class ConnectionState {
  const ConnectionState({
    required this.status,
    this.lastChecked,
    this.lastSuccess,
    this.responseTimeMs,
    this.serverLastUpdated,
    this.runStatus,
    this.failedSources = 0,
    this.consecutiveFailures = 0,
    this.messageAr = '',
    this.detailAr = '',
    this.failure,
  });

  final ConnectionStatus status;
  final DateTime? lastChecked;
  final DateTime? lastSuccess;
  final int? responseTimeMs;
  final DateTime? serverLastUpdated;
  final RunStatus? runStatus;
  final int failedSources;
  final int consecutiveFailures;
  final String messageAr;
  final String detailAr;
  final SyncFailure? failure;

  bool get isChecking => status == ConnectionStatus.checking;

  ConnectionState copyWith({
    ConnectionStatus? status,
    DateTime? lastChecked,
    DateTime? lastSuccess,
    int? responseTimeMs,
    DateTime? serverLastUpdated,
    RunStatus? runStatus,
    int? failedSources,
    int? consecutiveFailures,
    String? messageAr,
    String? detailAr,
    SyncFailure? failure,
  }) {
    return ConnectionState(
      status: status ?? this.status,
      lastChecked: lastChecked ?? this.lastChecked,
      lastSuccess: lastSuccess ?? this.lastSuccess,
      responseTimeMs: responseTimeMs ?? this.responseTimeMs,
      serverLastUpdated: serverLastUpdated ?? this.serverLastUpdated,
      runStatus: runStatus ?? this.runStatus,
      failedSources: failedSources ?? this.failedSources,
      consecutiveFailures: consecutiveFailures ?? this.consecutiveFailures,
      messageAr: messageAr ?? this.messageAr,
      detailAr: detailAr ?? this.detailAr,
      failure: failure ?? this.failure,
    );
  }
}
