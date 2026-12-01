/// أدوات تحقق الرابط والسلامة عند الفتح.
library;

import 'package:arabic_news/core/utils/json_utils.dart';

/// هل الرابط http/https صالح للفتح؟
bool isSafeHttpUrl(Object? value) => isHttpUrl(value);

/// معرّف مصدر آمن من نص حر (للاستخدام في قاعدة البيانات فقط).
String sanitizeSourceId(String value) {
  final normalized = value.trim().toLowerCase();
  final buffer = StringBuffer();
  for (final rune in normalized.runes) {
    if ((rune >= 0x61 && rune <= 0x7A) ||
        (rune >= 0x30 && rune <= 0x39) ||
        rune == 0x5F ||
        rune == 0x2D) {
      buffer.writeCharCode(rune);
    }
  }
  final result = buffer.toString();
  return result.isEmpty ? 'custom' : result;
}
