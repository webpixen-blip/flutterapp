// This file is auto-generated. DO NOT hand-edit it.
//
// Generate it for real by running, in the project root:
//
//   dart pub global activate flutterfire_cli
//   flutterfire configure --project=luminous-smithy-498007-m1
//
// That command will detect your existing Firebase project and overwrite
// this placeholder with real platform configs (Android/iOS/web).

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'run `flutterfire configure`.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform - '
          'run `flutterfire configure`.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'luminous-smithy-498007-m1',
    storageBucket: 'luminous-smithy-498007-m1.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'luminous-smithy-498007-m1',
    storageBucket: 'luminous-smithy-498007-m1.appspot.com',
    iosBundleId: 'com.yourcompany.posapp',
  );
}
