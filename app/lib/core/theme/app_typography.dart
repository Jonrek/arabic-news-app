/// نظام الخطوط العربية.
///
/// القرار المعتمد: **خطوط النظام فقط**، بلا ملفات خطوط مضمّنة وبلا تحميل
/// وقت التشغيل. القائمة أدناه ترتيب تفضيل واضح، ويبدأ النظام من خط AFDKO/
/// Noto المثبّت على الجهاز أو المتصفح.
library;

import 'package:flutter/material.dart';

class AppTypography {
  const AppTypography._();

  /// لا نضبط `fontFamily` صراحةً كي يبقى اختيار الخط الأفضل للمنصة،
  /// لكننا نقدّم بدائل عربية صريحة عند غيابه.
  static const List<String> fontFamilyFallback = <String>[
    'Noto Naskh Arabic',
    'Noto Sans Arabic',
    'Segoe UI',
    'Tahoma',
    'Arial',
    'sans-serif',
  ];

  static const TextStyle _base = TextStyle(
    fontFamilyFallback: fontFamilyFallback,
    locale: Locale('ar'),
    height: 1.45,
  );

  static TextTheme textTheme(Color textColor, Color secondaryColor) {
    return TextTheme(
      displayLarge: _base.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        height: 1.22,
        letterSpacing: -0.3,
        color: textColor,
      ),
      displayMedium: _base.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: textColor,
      ),
      headlineLarge: _base.copyWith(
        fontSize: 25,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: textColor,
      ),
      headlineMedium: _base.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: textColor,
      ),
      titleLarge: _base.copyWith(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: textColor,
      ),
      titleMedium: _base.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 1.45,
        color: textColor,
      ),
      titleSmall: _base.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.45,
        color: textColor,
      ),
      bodyLarge: _base.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w400,
        height: 1.75,
        color: textColor,
      ),
      bodyMedium: _base.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.7,
        color: textColor,
      ),
      bodySmall: _base.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: secondaryColor,
      ),
      labelLarge: _base.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: textColor,
      ),
      labelMedium: _base.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: secondaryColor,
      ),
      labelSmall: _base.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.3,
        color: secondaryColor,
      ),
    );
  }

  /// نمط مخصّص للعنوان الطويل داخل البطاقة.
  static TextStyle cardTitle({
    required Color color,
    required bool featured,
  }) {
    return _base.copyWith(
      fontSize: featured ? 21 : 17,
      fontWeight: featured ? FontWeight.w700 : FontWeight.w600,
      height: featured ? 1.4 : 1.5,
      color: color,
    );
  }

  /// نمط الملخص العربي (جملة واحدة).
  static TextStyle summary(Color color, {bool featured = false}) {
    return _base.copyWith(
      fontSize: featured ? 16 : 14,
      height: 1.7,
      color: color,
    );
  }
}
