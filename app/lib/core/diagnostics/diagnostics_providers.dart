import 'package:arabic_news/core/database/app_database.dart';
import 'package:arabic_news/core/diagnostics/diagnostics_log_sink.dart';
import 'package:arabic_news/core/diagnostics/diagnostics_logger.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// ملف السجل داخل مساحة التخزين الخاصة (JSONL مع تدوير).
final Provider<DiagnosticsLogSink> diagnosticsLogSinkProvider =
    Provider<DiagnosticsLogSink>((ref) {
      final sink = FileDiagnosticsLogSink();
      ref.onDispose(sink.dispose);
      return sink;
    });

final Provider<DiagnosticsLogger> diagnosticsLoggerProvider =
    Provider<DiagnosticsLogger>((ref) {
      return DiagnosticsLogger(
        sink: ref.watch(diagnosticsLogSinkProvider),
        appVersion: kAppVersion,
      );
    });

/// اختبار قراءة/كتابة سريع داخل التخزين المحلي دون المساس ببيانات المستخدم.
class DatabaseProbeResult {
  const DatabaseProbeResult({
    required this.ok,
    this.message = '',
    this.durationMs = 0,
  });

  final bool ok;
  final String message;
  final int durationMs;
}

class DatabaseProbe {
  const DatabaseProbe();

  /// ينشئ جدولًا مؤقتًا، يكتب سطرًا، يقرأه ثم يحذفه داخل معاملة واحدة.
  /// لا يلمس جداول المستخدم.
  Future<DatabaseProbeResult> run(AppDatabase database) async {
    final stopwatch = Stopwatch()..start();
    try {
      await database.transaction(() async {
        await database.customStatement(
          'CREATE TEMP TABLE IF NOT EXISTS diagnostics_probe '
          '(value TEXT NOT NULL)',
        );
        await database.customStatement('DELETE FROM diagnostics_probe');
        await database.customStatement(
          "INSERT INTO diagnostics_probe(value) VALUES ('ok')",
        );
        final row = await database
            .customSelect('SELECT COUNT(*) AS count FROM diagnostics_probe')
            .getSingle();
        if (row.read<int>('count') != 1) {
          throw StateError('read-back mismatch');
        }
        await database.customStatement('DELETE FROM diagnostics_probe');
      });
      stopwatch.stop();
      return DatabaseProbeResult(
        ok: true,
        message: 'تم اختبار قراءة/كتابة سجل مؤقت بنجاح.',
        durationMs: stopwatch.elapsedMilliseconds,
      );
    } catch (error) {
      stopwatch.stop();
      return DatabaseProbeResult(
        ok: false,
        message: 'تعذر اختبار التخزين المحلي: $error',
        durationMs: stopwatch.elapsedMilliseconds,
      );
    }
  }
}
