/// اتصال قاعدة البيانات على Android / iOS / Desktop.
///
/// هذا الملف لا يُترجم على الويب (انظر `connection.dart`).
library;

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift_flutter/drift_flutter.dart';

/// خيارات الاتصال الأصلي.
///
/// الإعداد الافتراضي لـ drift_flutter يختار مجلداً مؤقتاً آمناً داخل مساحة
/// التطبيق (مهم على Android لأن /tmp غير متاح). لا نفرض tempDirectoryPath=null
/// ولا نستخدم source=system لمكتبة sqlite3 في pubspec، لأن ذلك يحمّل libsqlite3
/// النظامية وقد يفشل حل رموز FFI (مثل sqlite3_initialize) على Android.
DriftNativeOptions nativeDatabaseOptions() {
  return const DriftNativeOptions(
    shareAcrossIsolates: true,
  );
}

QueryExecutor createDatabaseConnection() {
  return driftDatabase(
    name: 'news_app_db',
    native: nativeDatabaseOptions(),
  );
}
