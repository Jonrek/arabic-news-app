import 'dart:math' as math;

import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:drift/drift.dart';

/// أنواع الأحداث المسجّلة محلياً.
abstract final class FeedbackEventType {
  static const String negativeTopic = 'negative_topic';
  static const String hideOnly = 'hide_only';
  static const String opened = 'opened';
  static const String bookmarked = 'bookmarked';
  static const String manualBoost = 'manual_boost';
  static const String like = 'like';
  static const String dislike = 'dislike';
}

/// أنواع المصطلحات.
abstract final class TermType {
  static const String bigram = 'bigram';
  static const String keyword = 'keyword';
  static const String source = 'source';
  static const String category = 'category';

  static const Set<String> all = <String>{
    bigram,
    keyword,
    source,
    category,
  };
}

/// سقف الوزن المخزّن لمنع التضخم غير المحدود.
/// قيم الحدث الأصلية تبقى محفوظة في السجل كما هي.
const double kMaxAbsWeight = 20.0;

/// محرك الأوزان المحلي: أحداث مسجّلة + أوزان قابلة للتراجع تماماً مرة واحدة.
class InterestsDao {
  InterestsDao(this._db);

  final database.AppDatabase _db;

  Future<double> weight(String term, String termType) async {
    final row = await (_db.select(_db.userInterestWeights)
          ..where((table) =>
              table.term.equals(term) & table.termType.equals(termType)))
        .getSingleOrNull();
    return row?.weight ?? 0;
  }

  Future<List<database.UserInterestWeight>> allWeights() =>
      _db.select(_db.userInterestWeights).get();

  /// المصطلحات ذات الوزن السلبي، للعرض في «المواضيع المستبعدة».
  Future<List<database.UserInterestWeight>> negativeWeights() async {
    final query = _db.select(_db.userInterestWeights)
      ..where((table) => table.weight.isSmallerThanValue(0))
      ..orderBy([(table) => OrderingTerm.asc(table.weight)]);
    return query.get();
  }

  Stream<List<database.UserInterestWeight>> watchNegativeWeights() {
    final query = _db.select(_db.userInterestWeights)
      ..where((table) => table.weight.isSmallerThanValue(0))
      ..orderBy([(table) => OrderingTerm.asc(table.weight)]);
    return query.watch();
  }

  /// هل سُجّل هذا الحدث من قبل؟ (يمنع التكرار العرضي).
  Future<bool> eventExists(String eventKey) async {
    final row = await (_db.select(_db.userFeedbackEvents)
          ..where((table) => table.eventKey.equals(eventKey) & table.isReversed.equals(false)))
        .getSingleOrNull();
    return row != null;
  }

  /// تسجيل حدث وتعديل الأوزان في Transaction واحدة.
  /// يعيد `false` إن كان الحدث مسجّلاً مسبقاً (لا أثر مزدوج).
  Future<bool> applyEvent({
    required String eventKey,
    required String articleId,
    required String eventType,
    String? term,
    String? termType,
    required double weightDelta,
  }) async {
    if (!TermType.all.contains(termType)) return false;

    return _db.transaction(() async {
      final existing = await (_db.select(_db.userFeedbackEvents)
            ..where((table) => table.eventKey.equals(eventKey)))
          .getSingleOrNull();
      if (existing != null && !existing.isReversed) return false;
      if (existing != null && existing.isReversed) {
        await (_db.delete(_db.userFeedbackEvents)..where((tbl) => tbl.eventKey.equals(eventKey))).go();
      }

      await _db.into(_db.userFeedbackEvents).insert(
            database.UserFeedbackEventsCompanion.insert(
              eventKey: eventKey,
              articleId: articleId,
              eventType: eventType,
              term: Value(term),
              termType: Value(termType),
              weightDelta: weightDelta,
              createdAt: DateTime.now().toUtc().millisecondsSinceEpoch,
            ),
          );

      if (term != null && termType != null) {
        await _addWeight(term, termType, weightDelta);
      }
      return true;
    });
  }

  /// عكس حدث سابق بالكامل، مرة واحدة فقط.
  Future<bool> undoEvent(String eventKey) async {
    return _db.transaction(() async {
      final event = await (_db.select(_db.userFeedbackEvents)
            ..where((table) => table.eventKey.equals(eventKey)))
          .getSingleOrNull();
      if (event == null || event.isReversed) return false;

      final term = event.term;
      final termType = event.termType;
      if (term != null && termType != null) {
        await _addWeight(term, termType, -event.weightDelta);
      }

      final statement = _db.update(_db.userFeedbackEvents);
      statement.where((table) => table.eventKey.equals(eventKey));
      await statement.write(
        database.UserFeedbackEventsCompanion(
          isReversed: const Value(true),
          reversedAt: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
        ),
      );
      return true;
    });
  }

  Future<void> _addWeight(String term, String termType, double delta) async {
    final current = await weight(term, termType);
    final next = (current + delta).clamp(-kMaxAbsWeight, kMaxAbsWeight);
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    await _db.into(_db.userInterestWeights).insert(
          database.UserInterestWeightsCompanion.insert(
            term: term,
            termType: termType,
            weight: Value(next.toDouble()),
            updatedAt: now,
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  /// إعادة تفعيل مصطلح: الوزن صفر، والسجل التاريخي محفوظ.
  Future<void> resetTerm(String term, String termType) async {
    final statement = _db.update(_db.userInterestWeights);
    statement.where(
      (table) => table.term.equals(term) & table.termType.equals(termType),
    );
    await statement.write(
      database.UserInterestWeightsCompanion(
        weight: const Value(0.0),
        updatedAt: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
      ),
    );
  }

  /// حذف كل الأوزان مع الإبقاء على السجل (لخيار «إدارة سجل الاهتمامات»).
  Future<void> clearWeights() => _db.delete(_db.userInterestWeights).go();

  /// حذف كل الأوزان والسجل معاً (استعادة كاملة).
  Future<void> clearAll() async {
    await _db.transaction(() async {
      await _db.delete(_db.userInterestWeights).go();
      await _db.delete(_db.userFeedbackEvents).go();
    });
  }

  /// الاحتفاظ بالأحداث 90 يوماً كحد أقصى.
  Future<int> pruneEvents({int days = 90}) async {
    final cutoff = DateTime.now()
        .toUtc()
        .subtract(Duration(days: days))
        .millisecondsSinceEpoch;
    return (_db.delete(_db.userFeedbackEvents)
          ..where((table) => table.createdAt.isSmallerThanValue(cutoff)))
        .go();
  }

  /// يقرأ تقييمات مجموعة مقالات استعلاماتٍ دفعية بدل استعلامين لكل مقال.
  Future<Map<String, String>> reactionsForArticleIds(List<String> articleIds) async {
    if (articleIds.isEmpty) return const <String, String>{};
    final keys = <String>[
      for (final id in articleIds) 'reaction_like:$id',
      for (final id in articleIds) 'reaction_dislike:$id',
    ];
    final out = <String, String>{};
    // تقسيم إلى دفعات لتجنب تجاوز حد متغيرات SQLite عند القوائم الكبيرة.
    const chunkSize = 400;
    for (var start = 0; start < keys.length; start += chunkSize) {
      final slice = keys.sublist(start, math.min(start + chunkSize, keys.length));
      final rows = await (_db.select(_db.userFeedbackEvents)
            ..where(
              (table) =>
                  table.eventKey.isIn(slice) & table.isReversed.equals(false),
            ))
          .get();
      for (final row in rows) {
        final key = row.eventKey;
        if (key.startsWith('reaction_like:')) {
          final id = key.substring('reaction_like:'.length);
          if (!id.contains(':')) out.putIfAbsent(id, () => 'like');
        } else if (key.startsWith('reaction_dislike:')) {
          final id = key.substring('reaction_dislike:'.length);
          if (!id.contains(':')) out.putIfAbsent(id, () => 'dislike');
        }
      }
    }
    return out;
  }

  Future<void> upsertReaction({
    required String articleId,
    required String? reaction,
    required String category,
    required String sourceName,
    required List<String> keywords,
  }) async {
    // Reaction persistence is handled through user_feedback_events in NewsFeedController.
  }

  Future<String?> reactionFor(String articleId) async {
    if (await eventExists('reaction_like:$articleId')) return 'like';
    if (await eventExists('reaction_dislike:$articleId')) return 'dislike';
    return null;
  }

  /// يحذف تقييمات المقالات مع عكس تأثيرها على الأوزان قبل الحذف.
  ///
  /// الحذف المباشر كان يترك أوزان الاهتمامات القديمة (أثر جانبي بلا حدث يسمح
  /// بعكسه لاحقاً). نعكس هنا كل حدث غير معكوس ثم نحذف سجلات التقييم كلها.
  Future<void> clearReactions() async {
    await _db.transaction(() async {
      final rows = await (_db.select(_db.userFeedbackEvents)
            ..where(
              (table) =>
                  table.eventKey.like('reaction_like:%') |
                  table.eventKey.like('reaction_dislike:%'),
            ))
          .get();
      for (final row in rows) {
        if (row.isReversed) continue;
        final term = row.term;
        final termType = row.termType;
        if (term != null && termType != null) {
          await _addWeight(term, termType, -row.weightDelta);
        }
      }
      await (_db.delete(_db.userFeedbackEvents)
            ..where(
              (table) =>
                  table.eventKey.like('reaction_like:%') |
                  table.eventKey.like('reaction_dislike:%'),
            ))
          .go();
    });
  }

  Future<void> clearAllReactionsAndSignals() async {
    await clearReactions();
  }


  Future<void> clearReactionSideEffects(String articleId, String reaction) async {
    final prefix = reaction == 'like' ? 'reaction_like:$articleId' : 'reaction_dislike:$articleId';
    // Undo known side-effect keys.
    for (final suffix in ['', ':source', ':category', ':keyword']) {
      await undoEvent('$prefix$suffix');
    }
  }
}
