/// مصارف سجل التشخيص: ملف JSONL داخل مساحة التطبيق، وذاكرة للاختبارات.
library;

import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// واجهة كتابة/قراءة سجل التشخيص.
abstract interface class DiagnosticsLogSink {
  Future<void> writeLine(String line);

  /// الأسطر من الأقدم إلى الأحدث.
  Future<List<String>> readLines();

  Future<void> clear();

  Future<void> dispose();
}

/// ملفات JSONL مع تدوير بالحجم وحد لعدد الملفات.
///
/// الكتابة متسلسلة داخل نفس الكائن، فلا تتداخل السطور عند تزامن المزامنة
/// مع فحص الخادم وتصدير السجل.
class FileDiagnosticsLogSink implements DiagnosticsLogSink {
  FileDiagnosticsLogSink({
    Directory? directory,
    this.maxBytes = 256 * 1024,
    this.maxFiles = 3,
    Future<Directory> Function()? directoryProvider,
  }) : _directoryOverride = directory,
       _directoryProvider = directoryProvider ?? getApplicationSupportDirectory;

  static const String _baseName = 'diagnostics';

  final Directory? _directoryOverride;
  final Future<Directory> Function() _directoryProvider;
  final int maxBytes;
  final int maxFiles;

  Directory? _resolvedDirectory;
  Future<void> _tail = Future<void>.value();

  @override
  Future<void> writeLine(String line) {
    final next = _tail.then((_) => _writeLine(line));
    _tail = next.catchError((Object _) {});
    return next;
  }

  Future<void> _writeLine(String line) async {
    final directory = await _ensureDirectory();
    final current = _currentFile(directory);
    var length = 0;
    try {
      length = current.lengthSync();
    } on FileSystemException {
      length = 0;
    }
    if (length > 0 && length + line.length + 1 > maxBytes) {
      await _rotate(directory);
    }
    current.writeAsStringSync('$line\n', mode: FileMode.append, flush: true);
  }

  Future<void> _rotate(Directory directory) async {
    final separator = Platform.pathSeparator;
    final oldest = File(
      '${directory.path}$separator$_baseName.${maxFiles - 1}.jsonl',
    );
    if (oldest.existsSync()) oldest.deleteSync();

    for (var index = maxFiles - 2; index >= 1; index--) {
      final source = File('${directory.path}$separator$_baseName.$index.jsonl');
      if (!source.existsSync()) continue;
      final target = File(
        '${directory.path}$separator$_baseName.${index + 1}.jsonl',
      );
      if (target.existsSync()) target.deleteSync();
      source.renameSync(target.path);
    }

    final current = _currentFile(directory);
    if (current.existsSync()) {
      current.renameSync('${directory.path}$separator$_baseName.1.jsonl');
    }
  }

  File _currentFile(Directory directory) =>
      File('${directory.path}${Platform.pathSeparator}$_baseName.jsonl');

  Future<Directory> _ensureDirectory() async {
    final cached = _resolvedDirectory;
    if (cached != null) return cached;
    final base = _directoryOverride ?? await _directoryProvider();
    final directory = _directoryOverride != null
        ? base
        : Directory('${base.path}${Platform.pathSeparator}diagnostics');
    if (!directory.existsSync()) {
      directory.createSync(recursive: true);
    }
    _resolvedDirectory = directory;
    return directory;
  }

  @override
  Future<List<String>> readLines() async {
    final directory = await _ensureDirectory();
    final lines = <String>[];
    for (var index = maxFiles - 1; index >= 1; index--) {
      final file = File(
        '${directory.path}${Platform.pathSeparator}$_baseName.$index.jsonl',
      );
      if (!file.existsSync()) continue;
      lines.addAll(_readFile(file));
    }
    final current = _currentFile(directory);
    if (current.existsSync()) {
      lines.addAll(_readFile(current));
    }
    return lines;
  }

  List<String> _readFile(File file) {
    try {
      final content = file.readAsStringSync();
      return content
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList(growable: false);
    } on FileSystemException {
      return const <String>[];
    }
  }

  @override
  Future<void> clear() async {
    final directory = await _ensureDirectory();
    for (var index = 0; index < maxFiles; index++) {
      final file = index == 0
          ? _currentFile(directory)
          : File(
              '${directory.path}${Platform.pathSeparator}$_baseName.$index.jsonl',
            );
      if (file.existsSync()) file.deleteSync();
    }
  }

  @override
  Future<void> dispose() async {
    try {
      await _tail;
    } catch (_) {
      // لا شيء: فشل التسجيل لا يُسقط التطبيق.
    }
  }
}

/// مصرف ذاكرة للاختبارات والمعاينة.
class InMemoryDiagnosticsLogSink implements DiagnosticsLogSink {
  final List<String> lines = <String>[];

  @override
  Future<void> writeLine(String line) async {
    lines.add(line);
  }

  @override
  Future<List<String>> readLines() async => List<String>.of(lines);

  @override
  Future<void> clear() async => lines.clear();

  @override
  Future<void> dispose() async {}
}
