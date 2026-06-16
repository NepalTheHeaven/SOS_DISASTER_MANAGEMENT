import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'iOS is not configured. Add GoogleService-Info.plist and run flutterfire configure.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDBJnSLM3f29G3wiAdzJ9UA2NwVE7uyLkY',
    appId: '1:939642648855:android:1f1f598494c2b50a2f9f52',
    messagingSenderId: '939642648855',
    projectId: 'sos-app-3bf3d',
    storageBucket: 'sos-app-3bf3d.firebasestorage.app',
  );

  // Web config — add if you enable Firebase Hosting / web support.
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDBJnSLM3f29G3wiAdzJ9UA2NwVE7uyLkY',
    appId: '1:939642648855:android:1f1f598494c2b50a2f9f52',
    messagingSenderId: '939642648855',
    projectId: 'sos-app-3bf3d',
    storageBucket: 'sos-app-3bf3d.firebasestorage.app',
    authDomain: 'sos-app-3bf3d.firebaseapp.com',
  );
}
