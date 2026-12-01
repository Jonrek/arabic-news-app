/// تصدير شرطي لاتصال قاعدة البيانات حسب المنصة.
library;

export 'connection_native.dart' if (dart.library.js_interop) 'connection_web.dart';
