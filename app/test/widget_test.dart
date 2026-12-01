import 'package:arabic_news/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// اختبارات الواجهة لا تعتمد على توقّف الحركة: مؤشر التحميل المستمر
/// يجعل pumpAndSettle لا ينتهي أبداً.
Future<void> pumpBriefly(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  testWidgets('التطبيق يبدأ باتجاه RTL ولغة عربية', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: ArabicNewsApp()));
    await pumpBriefly(tester);

    final directionality = tester.widget<Directionality>(
      find.byType(Directionality).first,
    );
    expect(directionality.textDirection, TextDirection.rtl);

    final materialApp = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    expect(materialApp.locale, const Locale('ar'));
  });

  testWidgets('الشاشة الرئيسية تعرض عنوان الأخبار', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: ArabicNewsApp()));
    await pumpBriefly(tester);

    expect(find.text('الأخبار'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('الانتقال إلى الإعدادات يعمل', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: ArabicNewsApp()));
    await pumpBriefly(tester);

    await tester.tap(find.byIcon(Icons.settings_outlined).first);
    await pumpBriefly(tester);

    expect(find.text('الإعدادات'), findsWidgets);
    expect(find.text('المظهر'), findsOneWidget);
  });
}
