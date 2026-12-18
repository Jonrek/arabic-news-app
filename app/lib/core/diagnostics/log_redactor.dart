/// تنقيح السجلات قبل كتابتها أو تصديرها.
///
/// الهدف حماية الخصوصية: لا Query Parameters كاملة، ولا Tokens أو مفاتيح أو
/// كلمات مرور أو رؤوس مصادقة، ولا رسائل طويلة بلا حد.
library;

class LogRedactor {
  const LogRedactor();

  static final RegExp _urlWithQuery = RegExp(
    r'(https?://[^\s?#]+)\?[^\s#]*',
    caseSensitive: false,
  );

  static final List<RegExp> _secretPatterns = <RegExp>[
    RegExp(
      r'(authorization|proxy-authorization)\s*[:=]\s*(?:bearer\s+)?[^\s,;]+',
      caseSensitive: false,
    ),
    RegExp(r'bearer\s+[A-Za-z0-9._~+/=-]+', caseSensitive: false),
    RegExp(
      r'(api[_-]?key|access[_-]?token|refresh[_-]?token|id[_-]?token|token|secret|password|passwd|pwd)'
      r'\s*[:=]\s*[^\s,;"&}]+',
      caseSensitive: false,
    ),
    RegExp(
      r'([?&](?:api[_-]?key|key|token|access[_-]?token|secret|password)=)[^&\s]+',
      caseSensitive: false,
    ),
    RegExp(
      r'"?(private_key|client_secret|client_id|firebase[_-]?key)"?\s*[:=]\s*"[^"]*"',
      caseSensitive: false,
    ),
  ];

  /// ينقّح نصاً واحداً ويقيد طوله.
  String redact(String? value, {int maxLength = 600}) {
    if (value == null) return '';
    var text = value;
    text = text.replaceAllMapped(
      _urlWithQuery,
      (match) => '${match.group(1)}?[redacted]',
    );
    for (final pattern in _secretPatterns) {
      text = text.replaceAllMapped(pattern, (match) {
        final prefix = match.group(1) ?? '';
        return prefix.isEmpty ? '[redacted]' : '$prefix[redacted]';
      });
    }
    if (text.length > maxLength) {
      return '${text.substring(0, maxLength)}…';
    }
    return text;
  }

  /// ينقّح خريطة إضافية بشكل متكرر.
  Map<String, Object?> redactMap(Map<String, Object?>? value) {
    if (value == null || value.isEmpty) return const <String, Object?>{};
    final result = <String, Object?>{};
    value.forEach((key, item) {
      final normalized = key.toLowerCase();
      if (normalized.contains('token') ||
          normalized.contains('secret') ||
          normalized.contains('password') ||
          normalized.contains('authorization') ||
          normalized.contains('api_key') ||
          normalized.contains('apikey')) {
        result[key] = '[redacted]';
      } else if (item is String) {
        result[key] = redact(item);
      } else if (item is Map) {
        result[key] = redactMap(item.map((k, v) => MapEntry(k.toString(), v)));
      } else if (item is Iterable) {
        result[key] = item
            .map((entry) => entry is String ? redact(entry) : entry)
            .toList(growable: false);
      } else {
        result[key] = item;
      }
    });
    return result;
  }
}
