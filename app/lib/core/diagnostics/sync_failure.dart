/// خطأ مزامنة مصنّف: يحمل التصنيف والمرحلة والرسالة المناسبة للمستخدم.
///
/// الرسالة التقنية لا تُعرض في الواجهة العامة؛ تُكتب في سجل التشخيص فقط.
library;

import 'package:arabic_news/core/diagnostics/diagnostic_event.dart';
import 'package:arabic_news/core/network/api_exceptions.dart';

/// خطأ واحد داخل دورة المزامنة أو فحص الخادم.
class SyncFailure {
  const SyncFailure({
    required this.category,
    required this.stage,
    required this.userMessage,
    required this.technicalMessage,
    this.exceptionType,
    this.stackTrace,
    this.endpoint,
    this.httpStatus,
    this.cause,
  });

  final DiagnosticCategory category;
  final DiagnosticStage stage;
  final String userMessage;
  final String technicalMessage;
  final String? exceptionType;
  final String? stackTrace;
  final String? endpoint;
  final int? httpStatus;
  final Object? cause;

  bool get isConnectivity => category.isConnectivity;
  bool get isServer => category.isServer;
  bool get isData => category.isData;
  bool get isStorage => category.isStorage;

  /// يحوّل أي استثناء إلى تصنيف صريح. لا يبتلع الخطأ ولا يخترع رسالة اتصال.
  factory SyncFailure.fromError(
    Object error, {
    required DiagnosticStage stage,
    String? endpoint,
    StackTrace? stackTrace,
  }) {
    if (error is ApiException) {
      final category = _categoryForApi(error);
      return SyncFailure(
        category: category,
        stage: stage,
        userMessage: error.userMessage,
        technicalMessage: '${error.kind.name}: ${error.message}',
        exceptionType: error.runtimeType.toString(),
        stackTrace: stackTrace?.toString(),
        endpoint: endpoint ?? error.endpoint,
        httpStatus: error.statusCode,
        cause: error.cause,
      );
    }

    if (error is FormatException) {
      return SyncFailure(
        category: DiagnosticCategory.modelParsing,
        stage: stage,
        userMessage:
            'تعذّر تحويل بيانات أحد العناصر. سنبقى على آخر نسخة محفوظة.',
        technicalMessage: error.message,
        exceptionType: error.runtimeType.toString(),
        stackTrace: stackTrace?.toString(),
        endpoint: endpoint,
        cause: error,
      );
    }

    final text = error.toString();
    final lower = text.toLowerCase();
    final looksDatabase =
        error.runtimeType.toString().toLowerCase().contains('drift') ||
        lower.contains('sqlite') ||
        lower.contains('database');
    final looksTransaction = lower.contains('transaction');

    if (looksTransaction) {
      return SyncFailure(
        category: DiagnosticCategory.transaction,
        stage: stage,
        userMessage:
            'تعذّر حفظ البيانات محلياً بأمان. لم تُفقد بياناتك السابقة.',
        technicalMessage: text,
        exceptionType: error.runtimeType.toString(),
        stackTrace: stackTrace?.toString(),
        endpoint: endpoint,
        cause: error,
      );
    }

    if (looksDatabase) {
      return SyncFailure(
        category: DiagnosticCategory.database,
        stage: stage,
        userMessage:
            'تعذّر الوصول إلى التخزين المحلي. سنبقى على آخر نسخة محفوظة.',
        technicalMessage: text,
        exceptionType: error.runtimeType.toString(),
        stackTrace: stackTrace?.toString(),
        endpoint: endpoint,
        cause: error,
      );
    }

    return SyncFailure(
      category: DiagnosticCategory.unexpected,
      stage: stage,
      userMessage: 'تعذّر إكمال هذه الخطوة. حاول مرة أخرى.',
      technicalMessage: text,
      exceptionType: error.runtimeType.toString(),
      stackTrace: stackTrace?.toString(),
      endpoint: endpoint,
      cause: error,
    );
  }

  static DiagnosticCategory _categoryForApi(ApiException error) {
    switch (error.kind) {
      case ApiErrorKind.network:
        return _looksLikeDns(error.cause)
            ? DiagnosticCategory.dns
            : DiagnosticCategory.network;
      case ApiErrorKind.timeout:
        return DiagnosticCategory.timeout;
      case ApiErrorKind.httpStatus:
        return DiagnosticCategory.http;
      case ApiErrorKind.invalidJson:
        return DiagnosticCategory.jsonParsing;
      case ApiErrorKind.schemaMismatch:
        return DiagnosticCategory.schemaVersion;
      case ApiErrorKind.invalidPayload:
        return DiagnosticCategory.jsonParsing;
      case ApiErrorKind.unsupportedPlatform:
        return DiagnosticCategory.unexpected;
      case ApiErrorKind.unknown:
        return DiagnosticCategory.unexpected;
    }
  }

  static bool _looksLikeDns(Object? cause) {
    if (cause == null) return false;
    final text = cause.toString().toLowerCase();
    return text.contains('failed host lookup') ||
        text.contains('nodename nor servname') ||
        text.contains('name or service not known') ||
        text.contains('no address associated') ||
        text.contains('getaddrinfo');
  }
}
