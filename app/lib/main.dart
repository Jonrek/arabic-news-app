import 'package:arabic_news/core/notifications/fcm_background.dart';
import 'package:arabic_news/core/providers/settings_providers.dart';
import 'package:arabic_news/core/router/app_router.dart';
import 'package:arabic_news/core/theme/app_theme.dart';
import 'package:arabic_news/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initializeFirebase();
  runApp(const ProviderScope(child: ArabicNewsApp()));
}

Future<void> _initializeFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (e) {
    // Firebase اختياري أثناء التطوير/على منصات غير مهيأة؛ التطبيق يظل يعمل
    // ومركز الإشعارات المحلي يبقى متاحاً.
    debugPrint('[firebase] init skipped: $e');
  }
}

/// جذر التطبيق: RTL صريح، لغة عربية، وثيم يتبع الإعداد المحلي.
class ArabicNewsApp extends ConsumerWidget {
  const ArabicNewsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    final router = ref.watch(appRouterProvider);
    final brightness = MediaQuery.platformBrightnessOf(context);
    final effectiveDark = mode == ThemeMode.dark ||
        (mode == ThemeMode.system && brightness == Brightness.dark);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: MaterialApp.router(
        title: 'أخبار',
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const <Locale>[Locale('ar')],
        localizationsDelegates: const <LocalizationsDelegate<Object>>[
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        builder: (context, child) {
          final media = MediaQuery.of(context);
          final resolved = effectiveDark ? AppTheme.dark : AppTheme.light;
          return MediaQuery(
            data: media.copyWith(
              // احترام تقليل الحركة على مستوى النظام.
              disableAnimations: media.disableAnimations,
            ),
            child: Theme(data: resolved, child: child ?? const SizedBox.shrink()),
          );
        },
        routerConfig: router,
      ),
    );
  }
}
