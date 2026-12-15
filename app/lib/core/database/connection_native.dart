/// اتصال قاعدة البيانات على Android / iOS / Desktop.
///
/// هذا الملف لا يُترجم على الويب (انظر `connection.dart`).
library;

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift_flutter/drift_flutter.dart';

/// خيارات الاتصال الأصلي.
///
/// drift_flutter يكتب المتغير العام sqlite3_temp_directory عند أول فتح.
/// على Android يُحمَّل sqlite3 من النظام (انظر hooks في pubspec.yaml)، وهذا
/// الرمز قد يكون غير متاح عبر FFI فيُرمى ArgumentError قبل أي SQL. نتخطى
/// هذا المسار ونعتمد PRAGMA temp_store = MEMORY في beforeOpen بدلًا منه.
DriftNativeOptions nativeDatabaseOptions() {
  return DriftNativeOptions(
    shareAcrossIsolates: true,
    tempDirectoryPath: () async => null,
  );
}

QueryExecutor createDatabaseConnection() {
  return driftDatabase(
    name: 'news_app_db',
    native: nativeDatabaseOptions(),
  );
}
