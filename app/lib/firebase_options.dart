import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase options generated manually for Android.
///
/// Source of truth for Android values: `android/app/google-services.json`.
/// Other platforms are intentionally unsupported until configured explicitly.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'configure Firebase web support before enabling it.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for this platform.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBFQJyrcljPiMuQMQeXdUcqraEZM6hQ-vY',
    appId: '1:732415566372:android:5f406bf2e0325cff53eeb1',
    messagingSenderId: '732415566372',
    projectId: 'arabic-news-app-51356',
    storageBucket: 'arabic-news-app-51356.firebasestorage.app',
  );
}
