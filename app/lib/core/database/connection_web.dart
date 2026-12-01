/// اتصال قاعدة البيانات على الويب.
///
/// يجب وضع أصول WASM و worker في `web/` قبل التشغيل،
/// وإلا يفشل فتح قاعدة البيانات في Chrome.
library;

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift_flutter/drift_flutter.dart';

QueryExecutor createDatabaseConnection() {
  return driftDatabase(
    name: 'news_app_db',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.dart.js'),
    ),
  );
}
