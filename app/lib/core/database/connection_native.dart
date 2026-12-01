/// اتصال قاعدة البيانات على Android / iOS / Desktop.
///
/// هذا الملف لا يُترجم على الويب (انظر `connection.dart`).
library;

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift_flutter/drift_flutter.dart';

QueryExecutor createDatabaseConnection() {
  return driftDatabase(
    name: 'news_app_db',
    native: const DriftNativeOptions(shareAcrossIsolates: true),
  );
}
