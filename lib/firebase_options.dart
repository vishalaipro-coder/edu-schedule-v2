// File generated for Firebase initialization.
// This file contains the Firebase configuration for all platforms.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
        return ios;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for Windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for Linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB_hObvT70VPCbgaGd8bG13saUF8A0cugY',
    appId: '1:1019467157362:android:71d980553ffd2b905517eb',
    messagingSenderId: '1019467157362',
    projectId: 'eduschedule-flutter',
    storageBucket: 'eduschedule-flutter.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC7MWkmKIj8F2gwovZ9A1oGVNRIekjLyvE',
    appId: '1:1019467157362:ios:c18ac5a25e8ca22e5517eb',
    messagingSenderId: '1019467157362',
    projectId: 'eduschedule-flutter',
    storageBucket: 'eduschedule-flutter.firebasestorage.app',
    iosBundleId: 'com.eduschedule.flutter',
  );
  
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyA7iJ_8i8mVenj5xIB7SiNQAeHAcuKZDNE',
    appId: '1:1019467157362:web:c33250dff4bb9d9a5517eb',
    messagingSenderId: '1019467157362',
    projectId: 'eduschedule-flutter',
    authDomain: 'eduschedule-flutter.firebaseapp.com',
    storageBucket: 'eduschedule-flutter.firebasestorage.app',
    measurementId: 'G-7ZSH23M5PF',
  );
}
