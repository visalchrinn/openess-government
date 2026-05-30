import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

// ignore_for_file: lines_longer_than_80_chars, avoid_classes_with_only_static_members
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAW8eXkxjFm1po-VS2GUdz085J1poS1j-s',
    appId: '1:322200377379:web:8d3579c8bf3e32ae373996',
    messagingSenderId: '322200377379',
    projectId: 'openess',
    authDomain: 'openess.firebaseapp.com',
    storageBucket: 'openess.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBIVEw9oPbqtMFV_SkAsDUSajoKZ77eVjk',
    appId: '1:322200377379:android:2fae0133593f7cfe373996',
    messagingSenderId: '322200377379',
    projectId: 'openess',
    storageBucket: 'openess.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAH8G7NJnviev7fCg01ENWDbfWFai2AY0U',
    appId: '1:322200377379:ios:51004b31bda43654373996',
    messagingSenderId: '322200377379',
    projectId: 'openess',
    storageBucket: 'openess.firebasestorage.app',
    iosBundleId: 'com.example.openess',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: 'YOUR_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_STORAGE_BUCKET',
    iosBundleId: 'YOUR_MACOS_BUNDLE_ID',
  );
}