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
    apiKey: 'AIzaSyBWWnfStZ6NUetKTAvN5R14jYsTrVZqxzw',
    appId: '1:990918227272:web:a9b24b7be774beae26ef7d',
    messagingSenderId: '990918227272',
    projectId: 'com-sbr-auratransist-3df2a',
    authDomain: 'com-sbr-auratransist-3df2a.firebaseapp.com',
    storageBucket: 'com-sbr-auratransist-3df2a.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyArGWqgRBm5KO_LxK3YOHJoPT0SGRSYE2M',
    appId: '1:990918227272:android:47539a2e8415e3bb26ef7d',
    messagingSenderId: '990918227272',
    projectId: 'com-sbr-auratransist-3df2a',
    storageBucket: 'com-sbr-auratransist-3df2a.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCgEMdNrk4dWsEL7rbhD9weDXy0r0flMwI',
    appId: '1:990918227272:ios:8efa081ab861a9f926ef7d',
    messagingSenderId: '990918227272',
    projectId: 'com-sbr-auratransist-3df2a',
    storageBucket: 'com-sbr-auratransist-3df2a.firebasestorage.app',
    iosBundleId: 'com.example.auraTransit',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCgEMdNrk4dWsEL7rbhD9weDXy0r0flMwI',
    appId: '1:990918227272:ios:8efa081ab861a9f926ef7d',
    messagingSenderId: '990918227272',
    projectId: 'com-sbr-auratransist-3df2a',
    storageBucket: 'com-sbr-auratransist-3df2a.firebasestorage.app',
    iosBundleId: 'com.example.auraTransit',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBWWnfStZ6NUetKTAvN5R14jYsTrVZqxzw',
    appId: '1:990918227272:web:33c1cc226c007c7d26ef7d',
    messagingSenderId: '990918227272',
    projectId: 'com-sbr-auratransist-3df2a',
    authDomain: 'com-sbr-auratransist-3df2a.firebaseapp.com',
    storageBucket: 'com-sbr-auratransist-3df2a.firebasestorage.app',
  );
}
