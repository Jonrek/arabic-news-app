/// نظام الألوان المركزي.
///
/// ممنوع استخدام `Color(0x...)` خارج هذا الملف.
/// الاتجاه: تحريري عربي حديث — حبر داكن، ورق دافئ، ونحاس هادئ كلون مساعد.
library;

import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  // الهوية
  static const Color primary = Color(0xFF12324A);
  static const Color primarySoft = Color(0xFF2C4F68);
  static const Color accent = Color(0xFFA4643C);
  static const Color accentSoft = Color(0xFFF3E6DC);

  // الوضع النهاري
  static const Color lightBackground = Color(0xFFFBF9F6);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF5F1EB);
  static const Color lightText = Color(0xFF1B2430);
  static const Color lightTextSecondary = Color(0xFF667085);
  static const Color lightBorder = Color(0xFFE7E1D9);
  static const Color lightShadow = Color(0x14000000);
  static const Color lightScrim = Color(0x99000000);

  // الوضع الليلي
  static const Color darkBackground = Color(0xFF10151C);
  static const Color darkSurface = Color(0xFF18212B);
  static const Color darkSurfaceAlt = Color(0xFF202B37);
  static const Color darkText = Color(0xFFF2F4F7);
  static const Color darkTextSecondary = Color(0xFFA6B0BC);
  static const Color darkBorder = Color(0xFF2C3844);
  static const Color darkShadow = Color(0x40000000);
  static const Color darkScrim = Color(0xCC000000);

  // درجات الأهمية
  static const Color highImportance = Color(0xFFB4472F);
  static const Color mediumImportance = Color(0xFFA4643C);
  static const Color normalImportance = Color(0xFF667085);

  // حالة القراءة والمزامنة
  static const Color unreadDot = Color(0xFFA4643C);
  static const Color stale = Color(0xFFB4472F);
  static const Color success = Color(0xFF2F7A5B);
  static const Color snackActionLight = Color(0xFFF0C9A8);

  // ألوان التصنيفات السبعة (متوازنة وغير فاقعة)
  static const Map<String, Color> categoryColors = <String, Color>{
    'سياسة': Color(0xFF5B6E96),
    'اقتصاد': Color(0xFF6E8159),
    'تقنية': Color(0xFF4E7D88),
    'محليات': Color(0xFF9A6A50),
    'رياضة': Color(0xFF7C6A9C),
    'صحة': Color(0xFF4F8A73),
    'منوعات': Color(0xFF8A7A62),
  };

  /// لون هادئ للتصنيف في الوضعين.
  static Color category(String value, {required bool isDark}) {
    final base = categoryColors[value] ?? normalImportance;
    if (!isDark) return base;
    return Color.fromARGB(
      _channel(base.a),
      _lighten(base.r),
      _lighten(base.g),
      _lighten(base.b),
    );
  }

  static int _channel(double value) =>
      (value * 255.0).round().clamp(0, 255);

  static int _lighten(double channel) {
    final value = _channel(channel) + 90;
    return value > 255 ? 255 : value;
  }

  /// لون خلفية شارة التصنيف.
  static Color categoryTint(String value, {required bool isDark}) {
    final base = category(value, isDark: isDark);
    return base.withValues(alpha: isDark ? 0.22 : 0.13);
  }

  /// لون درجة الأهمية.
  static Color importance(int score) {
    if (score >= 8) return highImportance;
    if (score >= 5) return mediumImportance;
    return normalImportance;
  }
}
