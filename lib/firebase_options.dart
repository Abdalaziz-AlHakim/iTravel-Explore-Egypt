// lib/firebase_options.dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web',
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDJ-xycQJIjToCdQfXrKUSgjEiydMHgdQU',
    appId: '1:88751797922:android:778aefb9c99e54c94509fb',
    messagingSenderId: '88751797922',
    projectId: 'itravel-3497e',
    storageBucket: 'itravel-3497e.firebasestorage.app',
  );

  // ⚠️ استبدل هذه القيم بالقيم الحقيقية من Firebase Console

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDJ-xycQJIjToCdQfXrKUSgjEiydMHgdQU',
    appId: '1:88751797922:android:778aefb9c99e54c94509fb',
    messagingSenderId: '88751797922',
    projectId: 'itravel-3497e',
    storageBucket: 'itravel-3497e.firebasestorage.app',
    iosBundleId: 'com.example.itravel',
    iosClientId: '88751797922-abc123def456.apps.googleusercontent.com',
  );
}
