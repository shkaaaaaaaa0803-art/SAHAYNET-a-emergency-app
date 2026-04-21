// ──────────────────────────────────────────────────────────────────────────────
// firebase_options.dart
//
// HOW TO GENERATE THIS FILE:
//
// 1. Install the FlutterFire CLI:
//    dart pub global activate flutterfire_cli
//
// 2. Log in to Firebase:
//    firebase login
//
// 3. Run in your project root:
//    flutterfire configure
//
// 4. Select your Firebase project → choose Android (and iOS if needed).
//    This will auto-generate this file with your real config values.
//
// DO NOT manually edit this file — always regenerate via flutterfire configure.
// ──────────────────────────────────────────────────────────────────────────────

// ignore_for_file: lines_longer_than_80_chars, avoid_classes_with_only_static_members
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web not configured. Run flutterfire configure.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('Unsupported platform.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDcv4-0M0vhVylXPZrGbqplFczyBaxzj2k',
    appId: '1:480031188701:android:625f6d5fda9446a04d1d34',
    messagingSenderId: '480031188701',
    projectId: 'sahaynet',
    storageBucket: 'sahaynet.firebasestorage.app',
  );

  // ── REPLACE these placeholder values by running: flutterfire configure ──

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCa6YxXtM6lm_zASzWvJFRVvYIUf1vD_Z8',
    appId: '1:480031188701:ios:2b495148f117a1a84d1d34',
    messagingSenderId: '480031188701',
    projectId: 'sahaynet',
    storageBucket: 'sahaynet.firebasestorage.app',
    iosBundleId: 'com.example.sahaynet',
  );

}