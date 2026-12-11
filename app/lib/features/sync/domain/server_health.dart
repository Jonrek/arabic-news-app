/// نتيجة فحص صحة الخادم عبر `meta.json` — مستقلة عن فحص الشبكة أو التخزين.
library;

import 'package:arabic_news/core/diagnostics/sync_failure.dart';
import 'package:arabic_news/shared/models/meta_info.dart';

enum ServerHealthStatus {
  ok,
  notConfigured,
  offline,
  timeout,
  httpError,
  invalidJson,
  schemaMismatch,
  missingFields,
  unexpected,
}

class ServerHealthResult {
  const ServerHealthResult({
    required this.status,
    required this.checkedAt,
    required this.messageAr,
    this.httpStatus,
    this.responseTimeMs,
    this.lastUpdatedUtc,
    this.runStatus,
    this.totalArticles,
    this.failedSources,
    this.failure,
  });

  final ServerHealthStatus status;
  final DateTime checkedAt;
  final String messageAr;
  final int? httpStatus;
  final int? responseTimeMs;
  final DateTime? lastUpdatedUtc;
  final RunStatus? runStatus;
  final int? totalArticles;
  final int? failedSources;
  final SyncFailure? failure;

  /// وصل ردّ من الخادم (حتى لو كانت بنيته غير صالحة).
  bool get isReachable =>
      status == ServerHealthStatus.ok ||
      status == ServerHealthStatus.invalidJson ||
      status == ServerHealthStatus.schemaMismatch ||
      status == ServerHealthStatus.missingFields;

  bool get isValid => status == ServerHealthStatus.ok;
}
