// Android-only options taken from android/app/google-services.json.
// Run `flutterfire configure` to regenerate this file for iOS / web too.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Run `flutterfire configure` to add web support.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
            'Run `flutterfire configure` to add support for this platform.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDZQGRmCNV-e4d2TeFjMi78ZkMdhi4DVR4',
    appId: '1:472572838430:android:d9865de10f103f8b86e40f',
    messagingSenderId: '472572838430',
    projectId: 'book-store-16dd3',
    storageBucket: 'book-store-16dd3.firebasestorage.app',
  );
}
