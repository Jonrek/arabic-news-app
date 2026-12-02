import 'package:arabic_news/core/utils/json_utils.dart';

/// إشعار واحد داخل مركز الإشعارات المحلي.
///
/// لا يُرسل أي شيء إلى الخادم؛ التخزين محلي بالكامل.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.kind,
    required this.isRead,
    required this.createdAt,
    required this.receivedAt,
    this.category,
    this.articleId,
    this.link,
  });

  final String id;
  final String title;
  final String body;
  final String kind; // manual | breaking | system
  final bool isRead;
  final DateTime createdAt;
  final DateTime receivedAt;
  final String? category;
  final String? articleId;
  final String? link;

  static AppNotification? tryFromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = asMap(raw);
    final id = asStringOrNull(json['id']) ?? asStringOrNull(json['message_id']);
    final title = asStringOrNull(json['title']);
    if (id == null || id.isEmpty || title == null || title.trim().isEmpty) {
      return null;
    }
    final createdAt = DateTime.tryParse(asString(json['created_at'])) ??
        DateTime.now().toUtc();
    final receivedAt = DateTime.tryParse(asString(json['received_at'])) ??
        DateTime.now().toUtc();
    return AppNotification(
      id: id,
      title: title.trim(),
      body: asString(json['body']),
      kind: asString(json['kind'], fallback: 'manual'),
      isRead: json['is_read'] == true,
      createdAt: createdAt.toUtc(),
      receivedAt: receivedAt.toUtc(),
      category: asStringOrNull(json['category']),
      articleId: asStringOrNull(json['article_id']),
      link: asStringOrNull(json['link']),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'body': body,
        'kind': kind,
        'is_read': isRead,
        'created_at': createdAt.toUtc().toIso8601String(),
        'received_at': receivedAt.toUtc().toIso8601String(),
        'category': category,
        'article_id': articleId,
        'link': link,
      };

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        body: body,
        kind: kind,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
        receivedAt: receivedAt,
        category: category,
        articleId: articleId,
        link: link,
      );
}
