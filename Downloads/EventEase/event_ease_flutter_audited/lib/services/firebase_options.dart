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
        return ios;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey:            'AIzaSyCBAN-nwEqSUNa4gMYwpuUoa14XEclBom8',
    authDomain:        'eventease-efd05.firebaseapp.com',
    projectId:         'eventease-efd05',
    storageBucket:     'eventease-efd05.firebasestorage.app',
    messagingSenderId: '82730600157',
    appId:             '1:82730600157:android:d3bd6da5515789613e7d34',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey:            'AIzaSyCBAN-nwEqSUNa4gMYwpuUoa14XEclBom8',
    appId:             '1:82730600157:android:d3bd6da5515789613e7d34',
    messagingSenderId: '82730600157',
    projectId:         'eventease-efd05',
    storageBucket:     'eventease-efd05.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey:            'AIzaSyCBAN-nwEqSUNa4gMYwpuUoa14XEclBom8',
    appId:             '1:82730600157:android:d3bd6da5515789613e7d34',
    messagingSenderId: '82730600157',
    projectId:         'eventease-efd05',
    storageBucket:     'eventease-efd05.firebasestorage.app',
    iosBundleId:       'com.eventease.event_ease',
  );
}
