import 'package:arabic_news/core/utils/json_utils.dart';
import 'package:arabic_news/shared/models/source_type.dart';

/// مصدر عام كما يرد في `sources_public.json`.
///
/// `enabled` هنا يعكس حالة السحابة، وليس تفضيل المستخدم المحلي.
class PublicSource {
  const PublicSource({
    required this.sourceId,
    required this.name,
    required this.type,
    required this.enabled,
    required this.url,
    required this.region,
    required this.language,
  });

  final String sourceId;
  final String name;
  final SourceType type;

  /// حالة التجميع في السحابة.
  final bool enabled;

  final String url;
  final String? region;
  final String? language;

  bool get isSocial => type.isSocial;

  factory PublicSource.fromJson(Map<String, dynamic> json) {
    final parsed = tryFromJson(json);
    if (parsed == null) {
      throw const FormatException('PublicSource: حقول إلزامية مفقودة أو غير صالحة');
    }
    return parsed;
  }

  static PublicSource? tryFromJson(Object? raw) {
    final json = asMap(raw);
    final sourceId = asStringOrNull(json['source_id']);
    final name = asStringOrNull(json['name']);
    final url = asStringOrNull(json['url']);
    final type = SourceType.tryParse(json['type']);

    if (sourceId == null || name == null || url == null || type == null) {
      return null;
    }

    return PublicSource(
      sourceId: sourceId,
      name: name,
      type: type,
      enabled: asBool(json['enabled'], fallback: true),
      url: url,
      region: asStringOrNull(json['region']),
      language: asStringOrNull(json['language']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'source_id': sourceId,
      'name': name,
      'type': type.wireValue,
      'enabled': enabled,
      'url': url,
      if (region != null) 'region': region,
      if (language != null) 'language': language,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is PublicSource && other.sourceId == sourceId;

  @override
  int get hashCode => sourceId.hashCode;
}
