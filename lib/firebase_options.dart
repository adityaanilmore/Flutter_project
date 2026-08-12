import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase configuration for TravelSync.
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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAMjKdqgXSPb3UdtlyYEjO7dhmFCK1sVvM',
    appId: '1:598440088766:android:5f83a09279412ff3ca7aef',
    messagingSenderId: '598440088766',
    projectId: 'travelsync-74128',
    storageBucket: 'travelsync-74128.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAMjKdqgXSPb3UdtlyYEjO7dhmFCK1sVvM',
    appId: '1:598440088766:android:5f83a09279412ff3ca7aef',
    messagingSenderId: '598440088766',
    projectId: 'travelsync-74128',
    storageBucket: 'travelsync-74128.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAMjKdqgXSPb3UdtlyYEjO7dhmFCK1sVvM',
    appId: '1:598440088766:android:5f83a09279412ff3ca7aef',
    messagingSenderId: '598440088766',
    projectId: 'travelsync-74128',
    storageBucket: 'travelsync-74128.firebasestorage.app',
  );
}
