import 'dart:convert';
import 'dart:io';

import 'package:arabic_news/core/diagnostics/diagnostic_event.dart';
import 'package:arabic_news/core/diagnostics/diagnostics_log_sink.dart';
import 'package:arabic_news/core/diagnostics/diagnostics_logger.dart';
import 'package:arabic_news/core/diagnostics/log_redactor.dart';
import 'package:arabic_news/core/diagnostics/sync_failure.dart';
import 'package:arabic_news/core/network/api_exceptions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LogRedactor', () {
    const redactor = LogRedactor();

    test('removes query strings from URLs', () {
      expect(
        redactor.redact('GET https://example.com/api?token=abc&q=1 failed'),
        'GET https://example.com/api?[redacted] failed',
      );
    });

    test('removes authorization and bearer secrets', () {
      final result = redactor.redact(
        'Authorization: Bearer abc.def.ghi\napi_key=SECRET123',
      );
      expect(result, isNot(contains('abc.def.ghi')));
      expect(result, isNot(contains('SECRET123')));
      expect(result, contains('[redacted]'));
    });

    test('redacts sensitive map keys recursively', () {
      final result = redactor.redactMap(<String, Object?>{
        'api_key': 'ABC',
        'note': 'https://x.test/path?token=1',
        'nested': <String, Object?>{'password': 'p', 'safe': 3},
      });
      expect(result['api_key'], '[redacted]');
      expect(result['note'], 'https://x.test/path?[redacted]');
      expect(
        (result['nested']! as Map<String, Object?>)['password'],
        '[redacted]',
      );
      expect((result['nested']! as Map<String, Object?>)['safe'], 3);
    });

    test('caps very long values', () {
      final result = redactor.redact('x' * 2000, maxLength: 100);
      expect(result.length, 101);
    });
  });

  group('SyncFailure', () {
    test('maps DNS failures separately from network failures', () {
      final dns = SyncFailure.fromError(
        const ApiException(
          ApiErrorKind.network,
          'down',
          cause: 'Failed host lookup: example.com',
        ),
        stage: DiagnosticStage.fetch,
      );
      final network = SyncFailure.fromError(
        const ApiException(ApiErrorKind.network, 'down'),
        stage: DiagnosticStage.fetch,
      );
      expect(dns.category, DiagnosticCategory.dns);
      expect(network.category, DiagnosticCategory.network);
    });

    test('maps timeout, http, json and schema explicitly', () {
      final timeout = SyncFailure.fromError(
        const ApiException(ApiErrorKind.timeout, 'slow'),
        stage: DiagnosticStage.fetch,
      );
      final http = SyncFailure.fromError(
        const ApiException(
          ApiErrorKind.httpStatus,
          'HTTP 500',
          statusCode: 500,
        ),
        stage: DiagnosticStage.fetch,
      );
      final json = SyncFailure.fromError(
        const ApiException(ApiErrorKind.invalidJson, 'bad json'),
        stage: DiagnosticStage.fetch,
      );
      final schema = SyncFailure.fromError(
        const SchemaVersionException(received: 2, endpoint: 'latest.json'),
        stage: DiagnosticStage.schemaValidation,
      );

      expect(timeout.category, DiagnosticCategory.timeout);
      expect(http.category, DiagnosticCategory.http);
      expect(http.httpStatus, 500);
      expect(json.category, DiagnosticCategory.jsonParsing);
      expect(schema.category, DiagnosticCategory.schemaVersion);
      expect(schema.isData, isTrue);
    });

    test('maps model, database and transaction failures', () {
      final model = SyncFailure.fromError(
        const FormatException('field missing'),
        stage: DiagnosticStage.modelParsing,
      );
      final database = SyncFailure.fromError(
        Exception('SqliteException: database is locked'),
        stage: DiagnosticStage.saveArticles,
      );
      final transaction = SyncFailure.fromError(
        Exception('transaction rolled back'),
        stage: DiagnosticStage.saveArticles,
      );
      final unexpected = SyncFailure.fromError(
        Exception('boom'),
        stage: DiagnosticStage.unknown,
      );

      expect(model.category, DiagnosticCategory.modelParsing);
      expect(database.category, DiagnosticCategory.database);
      expect(database.isStorage, isTrue);
      expect(transaction.category, DiagnosticCategory.transaction);
      expect(unexpected.category, DiagnosticCategory.unexpected);
    });
  });

  group('FileDiagnosticsLogSink', () {
    late Directory directory;

    setUp(() {
      directory = Directory.systemTemp.createTempSync('arabic_news_diag_');
    });

    tearDown(() {
      if (directory.existsSync()) directory.deleteSync(recursive: true);
    });

    test('rotates by size and keeps at most maxFiles files', () async {
      final sink = FileDiagnosticsLogSink(
        directory: directory,
        maxBytes: 120,
        maxFiles: 3,
      );
      for (var i = 0; i < 40; i++) {
        final payload = 'x' * 10;
        await sink.writeLine('{"i":$i,"payload":"$payload"}');
      }
      final files = directory
          .listSync()
          .whereType<File>()
          .where((file) => file.path.contains('diagnostics'))
          .toList();
      expect(files.length, lessThanOrEqualTo(3));

      final lines = await sink.readLines();
      expect(lines, isNotEmpty);
      expect(lines.length, lessThanOrEqualTo(40));
      for (final line in lines) {
        expect(jsonDecode(line), isA<Map<String, dynamic>>());
      }
    });

    test('serializes concurrent writes without corrupting lines', () async {
      final sink = FileDiagnosticsLogSink(
        directory: directory,
        maxBytes: 10 * 1024 * 1024,
        maxFiles: 3,
      );
      await Future.wait(<Future<void>>[
        for (var i = 0; i < 25; i++)
          sink.writeLine('{"concurrent":$i,"text":"ok"}'),
      ]);
      final lines = await sink.readLines();
      expect(lines, hasLength(25));
      for (final line in lines) {
        expect(jsonDecode(line), isA<Map<String, dynamic>>());
      }

      await sink.clear();
      expect(await sink.readLines(), isEmpty);
    });
  });

  test('DiagnosticsLogger writes redacted JSONL and never throws', () async {
    final sink = InMemoryDiagnosticsLogSink();
    final logger = DiagnosticsLogger(sink: sink);
    logger.info(
      category: DiagnosticCategory.network,
      stage: DiagnosticStage.fetch,
      endpoint: 'https://example.com/latest.json?token=abc',
      message: 'Authorization: Bearer SECRET',
      httpStatus: 500,
      durationMs: 12,
      extra: <String, Object?>{
        'api_key': 'ABC',
        'root': 'https://example.com/x?secret=1',
      },
    );
    await logger.flush();

    expect(sink.lines, hasLength(1));
    final decoded = jsonDecode(sink.lines.single) as Map<String, dynamic>;
    expect(decoded['category'], 'NETWORK_ERROR');
    expect(decoded['stage'], 'fetch_files');
    expect(decoded['endpoint'], 'https://example.com/latest.json?[redacted]');
    expect(decoded['message'], isNot(contains('SECRET')));
    expect(decoded['extra']['api_key'], '[redacted]');
    expect(decoded['extra']['root'], 'https://example.com/x?[redacted]');
  });

  test('a failing sink does not propagate to the caller', () async {
    final logger = DiagnosticsLogger(sink: _ThrowingSink());
    logger.error(
      category: DiagnosticCategory.unexpected,
      stage: DiagnosticStage.unknown,
      message: 'boom',
      exception: StateError('x'),
    );
    await logger.flush();
  });
}

class _ThrowingSink implements DiagnosticsLogSink {
  @override
  Future<void> writeLine(String line) async =>
      throw const FileSystemException();

  @override
  Future<List<String>> readLines() async => const <String>[];

  @override
  Future<void> clear() async {}

  @override
  Future<void> dispose() async {}
}
