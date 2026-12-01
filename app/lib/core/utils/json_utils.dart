/// أدوات تحويل JSON متسامحة.
///
/// كل قارئ هنا يقبل `null` والقيم من النوع الخاطئ ويعيد قيمة احتياطية،
/// حتى لا يُسقط حقل واحد ملفاً كاملاً.
library;

/// نص غير فارغ أو `null`.
String? asStringOrNull(Object? value) {
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  if (value is num) {
    return value.toString();
  }
  return null;
}

/// نص مع قيمة احتياطية.
String asString(Object? value, {String fallback = ''}) {
  return asStringOrNull(value) ?? fallback;
}

/// عدد صحيح مع حدود اختيارية.
int asInt(Object? value, {int fallback = 0, int? min, int? max}) {
  int result;
  if (value is int) {
    result = value;
  } else if (value is num) {
    result = value.toInt();
  } else if (value is String) {
    result = int.tryParse(value.trim()) ?? fallback;
  } else {
    result = fallback;
  }
  if (min != null && result < min) return min;
  if (max != null && result > max) return max;
  return result;
}

/// عدد عشري مع قيمة احتياطية.
double asDouble(Object? value, {double fallback = 0}) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim()) ?? fallback;
  return fallback;
}

/// منطقي مع قيمة احتياطية.
bool asBool(Object? value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is String) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1') return true;
    if (normalized == 'false' || normalized == '0') return false;
  }
  return fallback;
}

/// كائن JSON أو خريطة فارغة.
Map<String, dynamic> asMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, item) => MapEntry(key.toString(), item));
  }
  return const <String, dynamic>{};
}

/// قائمة من العناصر الخام (بدون تحويل النوع).
List<Object?> asList(Object? value) {
  if (value is List) return value;
  return const <Object?>[];
}

/// قائمة نصوص.
List<String> asStringList(Object? value) {
  return asList(value)
      .map((item) => asStringOrNull(item))
      .whereType<String>()
      .toList(growable: false);
}

/// تاريخ ISO-8601 محوّل إلى UTC، أو `null`.
///
/// يقبل القيم التي تنتهي بـ `Z` أو بإزاحة زمنية. القيم بلا منطقة زمنية
/// تُعامَل كـ UTC (السحابة ترسل UTC دائماً).
DateTime? parseUtcDateTime(Object? value) {
  if (value is DateTime) {
    return value.isUtc ? value : value.toUtc();
  }
  final raw = asStringOrNull(value);
  if (raw == null) return null;
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return null;
  return parsed.isUtc ? parsed : parsed.toUtc();
}

/// تاريخ UTC إلزامي، مع بديل ثانٍ.
DateTime? parseUtcDateTimeWithFallback(Object? primary, Object? secondary) {
  return parseUtcDateTime(primary) ?? parseUtcDateTime(secondary);
}

/// يتحقق أن النص رابط http/https صالح.
bool isHttpUrl(Object? value) {
  final raw = asStringOrNull(value);
  if (raw == null) return false;
  final uri = Uri.tryParse(raw);
  if (uri == null) return false;
  if (!uri.hasScheme || !uri.hasAuthority) return false;
  return uri.scheme == 'http' || uri.scheme == 'https';
}

/// يحوّل رابطاً غير صالح إلى `null` بدل إسقاط الكائن.
String? sanitizeImageUrl(Object? value) {
  if (!isHttpUrl(value)) return null;
  return asStringOrNull(value);
}
