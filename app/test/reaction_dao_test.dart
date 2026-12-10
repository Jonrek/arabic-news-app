import 'package:arabic_news/core/database/app_database.dart';
import 'package:arabic_news/core/database/daos/interests_dao.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('article reactions via feedback events work', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final dao = InterestsDao(db);

    await dao.applyEvent(
      eventKey: 'reaction_like:a1',
      articleId: 'a1',
      eventType: FeedbackEventType.like,
      term: 'topic',
      termType: TermType.bigram,
      weightDelta: 1.0,
    );
    expect(await dao.reactionFor('a1'), 'like');

    await dao.undoEvent('reaction_like:a1');
    await dao.applyEvent(
      eventKey: 'reaction_dislike:a1',
      articleId: 'a1',
      eventType: FeedbackEventType.dislike,
      term: 'topic',
      termType: TermType.bigram,
      weightDelta: -1.0,
    );
    expect(await dao.reactionFor('a1'), 'dislike');

    final map = await dao.reactionsForArticleIds(['a1', 'a2']);
    expect(map['a1'], 'dislike');
    expect(map.containsKey('a2'), isFalse);
  });

  test('clearReactions reverses its weight side effects exactly once', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final dao = InterestsDao(db);

    await dao.applyEvent(
      eventKey: 'reaction_like:a1',
      articleId: 'a1',
      eventType: FeedbackEventType.like,
      term: 'topic',
      termType: TermType.bigram,
      weightDelta: 2.0,
    );
    await dao.applyEvent(
      eventKey: 'reaction_like:a1:source',
      articleId: 'a1',
      eventType: FeedbackEventType.like,
      term: 'source-name',
      termType: TermType.source,
      weightDelta: 1.0,
    );
    expect(await dao.weight('topic', TermType.bigram), 2.0);
    expect(await dao.weight('source-name', TermType.source), 1.0);

    await dao.clearReactions();

    expect(await dao.reactionFor('a1'), isNull);
    expect(await dao.weight('topic', TermType.bigram), 0.0);
    expect(await dao.weight('source-name', TermType.source), 0.0);

    // استدعاء ثانٍ لا يعكس الأثر مرتين.
    await dao.clearReactions();
    expect(await dao.weight('topic', TermType.bigram), 0.0);
    expect(await dao.weight('source-name', TermType.source), 0.0);
  });
}
