/// واجهة تسجيل مركزية: تنقّح، تُسلسل، ولا تُسقط أبداً العملية الأساسية.
library;

import 'dart:convert';

import 'package:arabic_news/core/diagnostics/diagnostic_event.dart';
import 'package:arabic_news/core/diagnostics/diagnostics_log_sink.dart';
import 'package:arabic_news/core/diagnostics/log_redactor.dart';

/// نسخة التطبيق المدرجة في كل حدث (تُحدَّث يدوياً مع `pubspec.yaml`).
const String kAppVersion = '1.0.0+1';

class DiagnosticsLogger {
  DiagnosticsLogger({
    required this.sink,
    this.appVersion = kAppVersion,
    this.minimumLevel = DiagnosticLevel.debug,
    this.redactor = const LogRedactor(),
  });

  final DiagnosticsLogSink sink;
  final String appVersion;
  final DiagnosticLevel minimumLevel;
  final LogRedactor redactor;

  Future<void> _tail = Future<void>.value();

  /// يكتب حدثاً دون انتظار داخل مسار المزامنة. أي فشل في التسجيل يُبتلع
  /// عمداً بعد أن تُحاول الكتابة، لأن السجل أداة مساعدة لا شرط للنجاح.
  void log({
    required DiagnosticLevel level,
    required DiagnosticCategory category,
    required DiagnosticStage stage,
    String? message,
    String? endpoint,
    int? httpStatus,
    int? durationMs,
    int? receivedCount,
    int? parsedCount,
    int? savedCount,
    int? skippedCount,
    String? exceptionType,
    String? stackTrace,
    int? schemaVersion,
    int? attempt,
    String? networkStatus,
    String? serverStatus,
    Map<String, Object?>? extra,
  }) {
    if (level.index < minimumLevel.index) return;

    final event = DiagnosticEvent(
      timestamp: DateTime.now().toUtc(),
      level: level,
      category: category,
      stage: stage,
      endpoint: endpoint == null
          ? null
          : redactor.redact(endpoint, maxLength: 200),
      httpStatus: httpStatus,
      durationMs: durationMs,
      receivedCount: receivedCount,
      parsedCount: parsedCount,
      savedCount: savedCount,
      skippedCount: skippedCount,
      exceptionType: exceptionType,
      message: message == null ? null : redactor.redact(message),
      stackTrace: stackTrace == null
          ? null
          : redactor.redact(stackTrace, maxLength: 4000),
      appVersion: appVersion,
      schemaVersion: schemaVersion,
      attempt: attempt,
      networkStatus: networkStatus,
      serverStatus: serverStatus,
      extra: redactor.redactMap(extra),
    );

    final encoded = jsonEncode(event.toJson());
    _tail = _tail.then((_) => _write(encoded)).catchError((Object _) {});
  }

  Future<void> _write(String encoded) async {
    try {
      await sink.writeLine(encoded);
    } catch (_) {
      // فشل التسجيل لا يُسقط المزامنة.
    }
  }

  void debug({
    required DiagnosticStage stage,
    required DiagnosticCategory category,
    String? message,
    String? endpoint,
    int? durationMs,
    int? receivedCount,
    int? parsedCount,
    int? savedCount,
    int? skippedCount,
    int? httpStatus,
    Map<String, Object?>? extra,
  }) {
    log(
      level: DiagnosticLevel.debug,
      category: category,
      stage: stage,
      message: message,
      endpoint: endpoint,
      durationMs: durationMs,
      receivedCount: receivedCount,
      parsedCount: parsedCount,
      savedCount: savedCount,
      skippedCount: skippedCount,
      httpStatus: httpStatus,
      extra: extra,
    );
  }

  void info({
    required DiagnosticStage stage,
    required DiagnosticCategory category,
    String? message,
    String? endpoint,
    int? durationMs,
    int? receivedCount,
    int? parsedCount,
    int? savedCount,
    int? skippedCount,
    int? httpStatus,
    int? schemaVersion,
    String? networkStatus,
    String? serverStatus,
    Map<String, Object?>? extra,
  }) {
    log(
      level: DiagnosticLevel.info,
      category: category,
      stage: stage,
      message: message,
      endpoint: endpoint,
      durationMs: durationMs,
      receivedCount: receivedCount,
      parsedCount: parsedCount,
      savedCount: savedCount,
      skippedCount: skippedCount,
      httpStatus: httpStatus,
      schemaVersion: schemaVersion,
      networkStatus: networkStatus,
      serverStatus: serverStatus,
      extra: extra,
    );
  }

  void error({
    required DiagnosticStage stage,
    required DiagnosticCategory category,
    required String message,
    Object? exception,
    StackTrace? stackTrace,
    String? endpoint,
    int? httpStatus,
    int? durationMs,
    Map<String, Object?>? extra,
  }) {
    log(
      level: DiagnosticLevel.error,
      category: category,
      stage: stage,
      message: message,
      endpoint: endpoint,
      httpStatus: httpStatus,
      durationMs: durationMs,
      exceptionType: exception?.runtimeType.toString(),
      stackTrace: stackTrace?.toString(),
      extra: extra,
    );
  }

  /// ينتظر انتهاء كل الكتابات المعلّقة (لاختبارات والتصدير فقط).
  Future<void> flush() => _tail;
}
