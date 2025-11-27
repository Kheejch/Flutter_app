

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
        return macos;
      case TargetPlatform.windows:
        return windows;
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
    apiKey: 'AIzaSyDaDfaTvOibDSfOXyHN9WpiiBwU2X5n85Q',
    appId: '1:155047227212:web:0728e64399ef7bcbff29e9',
    messagingSenderId: '155047227212',
    projectId: 'flutter-app-cdfea',
    authDomain: 'flutter-app-cdfea.firebaseapp.com',
    storageBucket: 'flutter-app-cdfea.firebasestorage.app',
    measurementId: 'G-4H4Y3D1E2J',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAhtFlBJEm0cc2IdYey7Y282Ar9W9Z9mSk',
    appId: '1:155047227212:android:bb2459e613395939ff29e9',
    messagingSenderId: '155047227212',
    projectId: 'flutter-app-cdfea',
    storageBucket: 'flutter-app-cdfea.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBWR_T1WtxSGMvJSgK3HGmE4AcEwwTwsJg',
    appId: '1:155047227212:ios:a9ac1aed4030ba98ff29e9',
    messagingSenderId: '155047227212',
    projectId: 'flutter-app-cdfea',
    storageBucket: 'flutter-app-cdfea.firebasestorage.app',
    iosBundleId: 'com.example.myWebApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBWR_T1WtxSGMvJSgK3HGmE4AcEwwTwsJg',
    appId: '1:155047227212:ios:a9ac1aed4030ba98ff29e9',
    messagingSenderId: '155047227212',
    projectId: 'flutter-app-cdfea',
    storageBucket: 'flutter-app-cdfea.firebasestorage.app',
    iosBundleId: 'com.example.myWebApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDaDfaTvOibDSfOXyHN9WpiiBwU2X5n85Q',
    appId: '1:155047227212:web:16502b930f2818a1ff29e9',
    messagingSenderId: '155047227212',
    projectId: 'flutter-app-cdfea',
    authDomain: 'flutter-app-cdfea.firebaseapp.com',
    storageBucket: 'flutter-app-cdfea.firebasestorage.app',
    measurementId: 'G-4PY1SGQR9F',
  );

}