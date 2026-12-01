import 'package:arabic_news/core/utils/json_utils.dart';

/// أنواع المصادر الأربعة المسموح بها فقط.
enum SourceType {
  directRss('direct_rss', 'RSS مباشر'),
  googleNewsRss('google_news_rss', 'Google News'),
  fetchrssFacebook('fetchrss_facebook', 'فيسبوك'),
  telegramPublic('telegram_public', 'تيليغرام');

  const SourceType(this.wireValue, this.labelAr);

  /// القيمة كما ترد في JSON.
  final String wireValue;

  /// تسمية عربية للعرض.
  final String labelAr;

  /// `true` للنوعين الاجتماعيين.
  bool get isSocial =>
      this == SourceType.fetchrssFacebook || this == SourceType.telegramPublic;

  /// `true` للنوعين الصحفيين.
  bool get isNews =>
      this == SourceType.directRss || this == SourceType.googleNewsRss;

  static SourceType? tryParse(Object? value) {
    final raw = asStringOrNull(value);
    if (raw == null) return null;
    for (final type in SourceType.values) {
      if (type.wireValue == raw) return type;
    }
    return null;
  }
}
