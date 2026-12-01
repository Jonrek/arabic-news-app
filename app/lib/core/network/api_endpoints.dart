/// عناوين الملفات الستة التي تستهلكها الواجهة.
///
/// العنوان يأتي حصراً من `--dart-define=NEWS_API_BASE_URL=...`.
/// لا يوجد عنوان افتراضي وهمي: عند الغياب تُستخدم البيانات المحلية،
/// ويُعرض للمستخدم أن مصدر الشبكة غير مهيّأ.
library;

/// لاحقة كل ملف مقابل اسمه المنطقي.
enum RemoteEndpoint {
  latest('latest.json'),
  social('social.json'),
  meta('meta.json'),
  appConfig('app_config.json'),
  adsConfig('ads_config.json'),
  sourcesPublic('sources_public.json');

  const RemoteEndpoint(this.fileName);

  final String fileName;
}

class ApiEndpoints {
  ApiEndpoints._(this.baseUrl);

  /// القيمة من بيئة البناء. فارغة = غير مهيّأ.
  final String baseUrl;

  bool get isConfigured => baseUrl.trim().isNotEmpty;

  static ApiEndpoints fromEnvironment() {
    const raw = String.fromEnvironment('NEWS_API_BASE_URL');
    return ApiEndpoints._(_normalize(raw));
  }

  /// للاختبارات المحلية فقط (خادم CORS محلي أو Fixtures).
  factory ApiEndpoints.forTesting(String baseUrl) {
    return ApiEndpoints._(_normalize(baseUrl));
  }

  static String _normalize(String value) {
    var trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      return '';
    }
    return trimmed;
  }

  Uri uri(RemoteEndpoint endpoint) {
    return Uri.parse('$baseUrl/${endpoint.fileName}');
  }

  static const Duration defaultTimeout = Duration(seconds: 15);
  static const int maxArticlesPerPage = 60;
}
