/// أخطاء طبقة الشبكة والتحقق، مصنّفة لتسمح للواجهة بعرض رسالة مفهومة
/// دون كشف تفاصيل تقنية للمستخدم.
library;

/// أصل الخطأ.
enum ApiErrorKind {
  network,
  timeout,
  httpStatus,
  invalidJson,
  schemaMismatch,
  invalidPayload,
  unsupportedPlatform,
  unknown,
}

/// خطأ موحّد لكل عمليات الجلب.
class ApiException implements Exception {
  const ApiException(
    this.kind,
    this.message, {
    this.statusCode,
    this.endpoint,
    this.cause,
  });

  final ApiErrorKind kind;
  final String message;
  final int? statusCode;
  final String? endpoint;
  final Object? cause;

  /// رسالة عربية جاهزة للعرض.
  String get userMessage {
    switch (kind) {
      case ApiErrorKind.network:
        return 'تعذّر الاتصال بالشبكة. تحقّق من اتصالك وحاول مرة أخرى.';
      case ApiErrorKind.timeout:
        return 'انتهت مهلة الاتصال بالخادم. حاول مرة أخرى.';
      case ApiErrorKind.httpStatus:
        return 'الخادم ردّ بخطأ (${statusCode ?? 'غير معروف'}). حاول لاحقاً.';
      case ApiErrorKind.invalidJson:
        return 'وصلت بيانات غير صالحة من الخادم. سنبقى على آخر نسخة محفوظة.';
      case ApiErrorKind.schemaMismatch:
        return 'إصدار البيانات غير مدعوم في هذا الإصدار من التطبيق.';
      case ApiErrorKind.invalidPayload:
        return 'بنية البيانات غير متوقعة. سنبقى على آخر نسخة محفوظة.';
      case ApiErrorKind.unsupportedPlatform:
        return 'هذه العملية غير مدعومة على هذه المنصة.';
      case ApiErrorKind.unknown:
        return 'حدث خطأ غير متوقع. حاول مرة أخرى.';
    }
  }

  @override
  String toString() {
    final buffer = StringBuffer('ApiException(${kind.name}: $message');
    if (statusCode != null) buffer.write(', status=$statusCode');
    if (endpoint != null) buffer.write(', endpoint=$endpoint');
    buffer.write(')');
    return buffer.toString();
  }
}

/// إصدار مخطط غير مدعوم.
class SchemaVersionException extends ApiException {
  const SchemaVersionException({
    required int received,
    required String endpoint,
  }) : super(
          ApiErrorKind.schemaMismatch,
          'schema_version=$received غير مدعوم (المدعوم: 1)',
          endpoint: endpoint,
        );
}
