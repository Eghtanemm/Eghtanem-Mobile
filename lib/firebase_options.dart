import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD9O5KunN8w9E9Upv2Rv4vDJdaQhL1sSVw',
    appId: '1:522059150818:android:68e7ff618f9f1cffd035bb',
    messagingSenderId: '522059150818',
    projectId: 'eghtanem-mobile',
    storageBucket: 'eghtanem-mobile.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBgnJMBmN1In8s4vJg2tOwWsK9b4FpLzDA',
    appId: '1:522059150818:ios:f4f736a54c1e4a1ed035bb',
    messagingSenderId: '522059150818',
    projectId: 'eghtanem-mobile',
    storageBucket: 'eghtanem-mobile.firebasestorage.app',
    iosClientId:
        '522059150818-7ue9r3n08e9lfg6av51d2eptt7dhp2s3.apps.googleusercontent.com',
    iosBundleId: 'com.eghtanem.app',
  );
}
