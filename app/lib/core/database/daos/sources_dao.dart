import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:arabic_news/shared/models/public_source.dart' as model;
import 'package:drift/drift.dart';

/// المصادر العامة + مصادر المستخدم + كلمات الأولوية.
class SourcesDao {
  SourcesDao(this._db);

  final database.AppDatabase _db;

  Future<void> upsertPublicSources(List<model.PublicSource> sources) async {
    await _db.transaction(() async {
      final companions = sources
          .map(
            (source) => database.SourcesCompanion.insert(
              sourceId: source.sourceId,
              name: source.name,
              type: source.type.wireValue,
              url: source.url,
              region: Value(source.region),
              language: Value(source.language),
              cloudEnabled: Value(source.enabled),
            ),
          )
          .toList(growable: false);

      await _db.batch((batch) {
        batch.insertAll(
          _db.sources,
          companions,
          mode: InsertMode.insertOrReplace,
        );
      });
    });
  }

  /// لا تلمس `local_enabled`: تفضيل المستخدم محفوظ دائماً.
  Stream<List<database.Source>> watchSources() =>
      _db.select(_db.sources).watch();

  Future<void> setLocalEnabled(String sourceId, bool enabled) async {
    final statement = _db.update(_db.sources);
    statement.where((table) => table.sourceId.equals(sourceId));
    await statement.write(
      database.SourcesCompanion(localEnabled: Value(enabled)),
    );
  }

  /// مصادر RSS مخصّصة.
  Stream<List<database.CustomSource>> watchCustomSources() =>
      _db.select(_db.customSources).watch();

  /// المناطق المتاحة من المصادر العامة (للتصفية المحلية).
  Future<List<String>> availableRegions() async {
    final rows = await _db
        .customSelect(
          'SELECT DISTINCT region FROM sources '
          "WHERE region IS NOT NULL AND TRIM(region) != '' ORDER BY region",
          readsFrom: {_db.sources},
        )
        .get();
    return rows
        .map((row) => (row.read<String>('region')).trim().toUpperCase())
        .where((region) => region.isNotEmpty)
        .toList(growable: false);
  }

  /// معرفات المصادر التابعة لمنطقة معينة.
  Future<List<String>> sourceIdsForRegion(String region) async {
    final normalized = region.trim().toUpperCase();
    final query = _db.select(_db.sources)
      ..where((table) => table.region.upper().equals(normalized));
    final rows = await query.get();
    return rows.map((row) => row.sourceId).toList(growable: false);
  }

  Future<void> addCustomSource({
    required String sourceId,
    required String name,
    required String url,
  }) {
    return _db.into(_db.customSources).insert(
          database.CustomSourcesCompanion.insert(
            sourceId: sourceId,
            name: name,
            url: url,
            createdAt: DateTime.now().toUtc().millisecondsSinceEpoch,
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<int> removeCustomSource(String sourceId) {
    return (_db.delete(_db.customSources)
          ..where((table) => table.sourceId.equals(sourceId)))
        .go();
  }

  /// كلمات الأولوية.
  Stream<List<database.PriorityKeyword>> watchKeywords() {
    final query = _db.select(_db.priorityKeywords)
      ..orderBy([(table) => OrderingTerm.desc(table.boostScore)]);
    return query.watch();
  }

  Future<void> addKeyword(String term, double boostScore) {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    return _db.into(_db.priorityKeywords).insert(
          database.PriorityKeywordsCompanion.insert(
            term: term.trim(),
            boostScore: Value(boostScore.clamp(0.5, 5.0).toDouble()),
            createdAt: now,
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<int> removeKeyword(int id) {
    return (_db.delete(_db.priorityKeywords)
          ..where((table) => table.id.equals(id)))
        .go();
  }

  Future<int> updateKeywordWeight(int id, double boostScore) {
    final statement = _db.update(_db.priorityKeywords);
    statement.where((table) => table.id.equals(id));
    return statement.write(
      database.PriorityKeywordsCompanion(
        boostScore: Value(boostScore.clamp(0.5, 5.0).toDouble()),
      ),
    );
  }
}
