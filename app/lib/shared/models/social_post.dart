import 'package:arabic_news/core/utils/json_utils.dart';
import 'package:arabic_news/shared/models/source_type.dart';

/// منشور من مصدر عام (فيسبوك عبر FetchRSS أو قناة تيليغرام).
///
/// لا يحتوي تصنيفاً ولا درجة أهمية ولا ملخصاً — هذا ليس خبراً صحفياً.
class SocialPost {
  const SocialPost({
    required this.id,
    required this.title,
    required this.content,
    required this.url,
    required this.imageUrl,
    required this.sourceId,
    required this.sourceName,
    required this.sourceType,
    required this.publishedAt,
    required this.fetchedAt,
  });

  final String id;
  final String title;

  /// نص المنشور، قد يكون سلسلة فارغة.
  final String content;

  final String url;
  final String? imageUrl;
  final String sourceId;
  final String sourceName;

  /// `fetchrss_facebook` أو `telegram_public` فقط.
  final SourceType sourceType;

  final DateTime publishedAt;
  final DateTime fetchedAt;

  bool get hasImage => imageUrl != null;

  bool get isTelegram => sourceType == SourceType.telegramPublic;

  bool get isFacebook => sourceType == SourceType.fetchrssFacebook;

  /// النص المعروض: المحتوى إن وُجد، وإلا العنوان.
  String get displayText {
    final body = content.trim();
    if (body.isNotEmpty) return body;
    return title;
  }

  factory SocialPost.fromJson(Map<String, dynamic> json) {
    final parsed = tryFromJson(json);
    if (parsed == null) {
      throw const FormatException('SocialPost: حقول إلزامية مفقودة أو غير صالحة');
    }
    return parsed;
  }

  static SocialPost? tryFromJson(Object? raw) {
    final json = asMap(raw);
    final id = asStringOrNull(json['id']);
    final title = asStringOrNull(json['title']);
    final url = asStringOrNull(json['url']);
    final sourceId = asStringOrNull(json['source_id']);
    final sourceName = asStringOrNull(json['source_name']);

    if (id == null || title == null || url == null) return null;
    if (!isHttpUrl(url)) return null;
    if (sourceId == null || sourceName == null) return null;

    final publishedAt = parseUtcDateTimeWithFallback(
      json['published_at'],
      json['fetched_at'],
    );
    if (publishedAt == null) return null;

    final sourceType = SourceType.tryParse(json['source_type']);
    if (sourceType == null || !sourceType.isSocial) return null;

    return SocialPost(
      id: id,
      title: title,
      content: asString(json['content']),
      url: url,
      imageUrl: sanitizeImageUrl(json['image_url']),
      sourceId: sourceId,
      sourceName: sourceName,
      sourceType: sourceType,
      publishedAt: publishedAt,
      fetchedAt: parseUtcDateTime(json['fetched_at']) ?? publishedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'content': content,
      'url': url,
      'image_url': imageUrl,
      'source_id': sourceId,
      'source_name': sourceName,
      'source_type': sourceType.wireValue,
      'published_at': publishedAt.toUtc().toIso8601String(),
      'fetched_at': fetchedAt.toUtc().toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) => other is SocialPost && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'SocialPost($id, $sourceName)';
}
