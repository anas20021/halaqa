import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyAMbfZJRTbxn0mziCOVRqSbWaPKhjzV0jA',
    appId: '1:1097300365147:web:cdb433edd22854c1f7947e',
    messagingSenderId: '1097300365147',
    projectId: 'halaqa-17687',
    authDomain: 'halaqa-17687.firebaseapp.com',
    storageBucket: 'halaqa-17687.firebasestorage.app',
    measurementId: 'G-M1E38EDPNN',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyByC2aVoLfh-rw8lPDj-QLyZxCc888A83s',
    appId: '1:1097300365147:android:0ca9b0fd4545f967f7947e',
    messagingSenderId: '1097300365147',
    projectId: 'halaqa-17687',
    storageBucket: 'halaqa-17687.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyByC2aVoLfh-rw8lPDj-QLyZxCc888A83s',
    appId: '1:1097300365147:ios:placeholder_id', // Placeholder for iOS App ID
    messagingSenderId: '1097300365147',
    projectId: 'halaqa-17687',
    storageBucket: 'halaqa-17687.firebasestorage.app',
    iosBundleId: 'com.halaqa.quranapp',
  );
}
