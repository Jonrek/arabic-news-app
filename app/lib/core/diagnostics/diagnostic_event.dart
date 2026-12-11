/// نموذج حدث تشخيصي واحد يُكتب كسطر JSON في السجل الداخلي.
///
/// لا يحمل هذا النموذج أي نص خام من المستخدم: الرسائل والروابط تُنقَّح قبل
/// الكتابة بواسطة [LogRedactor] داخل [DiagnosticsLogger].
library;

enum DiagnosticLevel {
  debug('DEBUG'),
  info('INFO'),
  warning('WARN'),
  error('ERROR');

  const DiagnosticLevel(this.wireValue);

  final String wireValue;
}

/// تصنيف الخطأ، مطابق لأنواع الأخطاء المطلوبة صراحةً في التشخيص.
enum DiagnosticCategory {
  lifecycle('LIFECYCLE', 'دورة التشغيل'),
  network('NETWORK_ERROR', 'الشبكة'),
  dns('DNS_ERROR', 'DNS'),
  timeout('TIMEOUT', 'المهلة'),
  http('HTTP_ERROR', 'الخادم'),
  jsonParsing('JSON_PARSING_ERROR', 'تحليل JSON'),
  schemaVersion('SCHEMA_VERSION_ERROR', 'إصدار البيانات'),
  modelParsing('MODEL_PARSING_ERROR', 'تحويل البيانات'),
  database('DATABASE_ERROR', 'قاعدة البيانات'),
  transaction('TRANSACTION_ERROR', 'المعاملة'),
  storage('STORAGE_ERROR', 'التخزين المحلي'),
  logging('LOGGING_ERROR', 'سجل التشخيص'),
  unexpected('UNEXPECTED_ERROR', 'خطأ غير متوقع');

  const DiagnosticCategory(this.wireValue, this.labelAr);

  final String wireValue;
  final String labelAr;

  bool get isConnectivity =>
      this == DiagnosticCategory.network ||
      this == DiagnosticCategory.dns ||
      this == DiagnosticCategory.timeout;

  bool get isServer => this == DiagnosticCategory.http;

  bool get isData =>
      this == DiagnosticCategory.jsonParsing ||
      this == DiagnosticCategory.schemaVersion ||
      this == DiagnosticCategory.modelParsing;

  bool get isStorage =>
      this == DiagnosticCategory.database ||
      this == DiagnosticCategory.transaction ||
      this == DiagnosticCategory.storage;
}

/// المرحلة التي وقع فيها الحدث داخل دورة المزامنة أو الفحص.
enum DiagnosticStage {
  startup('startup'),
  networkCheck('network_check'),
  serverCheck('server_check'),
  fetch('fetch_files'),
  httpValidation('http_validate'),
  jsonDecode('json_decode'),
  schemaValidation('schema_validate'),
  modelParsing('model_parse'),
  saveArticles('save_articles'),
  saveSocial('save_social'),
  saveSources('save_sources'),
  saveConfig('save_config'),
  cleanup('cleanup'),
  readBack('read_back'),
  fullCheck('full_check'),
  exportLogs('export_logs'),
  unknown('unknown');

  const DiagnosticStage(this.wireValue);

  final String wireValue;
}

/// حدث تشخيصي واحد (سطر JSONL).
class DiagnosticEvent {
  const DiagnosticEvent({
    required this.timestamp,
    required this.level,
    required this.category,
    required this.stage,
    this.endpoint,
    this.httpStatus,
    this.durationMs,
    this.receivedCount,
    this.parsedCount,
    this.savedCount,
    this.skippedCount,
    this.exceptionType,
    this.message,
    this.stackTrace,
    this.appVersion,
    this.schemaVersion,
    this.attempt,
    this.networkStatus,
    this.serverStatus,
    this.extra,
  });

  final DateTime timestamp;
  final DiagnosticLevel level;
  final DiagnosticCategory category;
  final DiagnosticStage stage;
  final String? endpoint;
  final int? httpStatus;
  final int? durationMs;
  final int? receivedCount;
  final int? parsedCount;
  final int? savedCount;
  final int? skippedCount;
  final String? exceptionType;
  final String? message;
  final String? stackTrace;
  final String? appVersion;
  final int? schemaVersion;
  final int? attempt;
  final String? networkStatus;
  final String? serverStatus;
  final Map<String, Object?>? extra;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'timestamp': timestamp.toUtc().toIso8601String(),
      'level': level.wireValue,
      'category': category.wireValue,
      'stage': stage.wireValue,
      if (endpoint != null) 'endpoint': endpoint,
      if (httpStatus != null) 'http_status': httpStatus,
      if (durationMs != null) 'duration_ms': durationMs,
      if (receivedCount != null) 'received_count': receivedCount,
      if (parsedCount != null) 'parsed_count': parsedCount,
      if (savedCount != null) 'saved_count': savedCount,
      if (skippedCount != null) 'skipped_count': skippedCount,
      if (exceptionType != null) 'exception_type': exceptionType,
      if (message != null) 'message': message,
      if (stackTrace != null) 'stack_trace': stackTrace,
      if (appVersion != null) 'app_version': appVersion,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (attempt != null) 'attempt': attempt,
      if (networkStatus != null) 'network_status': networkStatus,
      if (serverStatus != null) 'server_status': serverStatus,
      if (extra != null && extra!.isNotEmpty) 'extra': extra,
    };
  }
}
