import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;
import 'package:flutter/material.dart' show TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'iOS/macOS FirebaseOptions are not configured.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // From your firebaseConfig (web)
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB244VDU4PKXBleQ0ttVNHJwJ9o2_nAC1M',
    authDomain: 'developer-document.firebaseapp.com',
    projectId: 'developer-document',
    storageBucket: 'developer-document.firebasestorage.app',
    messagingSenderId: '184553875424',
    appId: '1:184553875424:web:cfe6bb49ffc3c54ae42d85',
    measurementId: 'G-N04MWB7CQZ',
  );

  // From your android google-services.json
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCwibD1wzWIb6G4KPTYZ65Aq2k2il0sfV8',
    appId: '1:184553875424:android:c8669eec9a84ba25e42d85',
    messagingSenderId: '184553875424',
    projectId: 'developer-document',
    storageBucket: 'developer-document.firebasestorage.app',
  );
}