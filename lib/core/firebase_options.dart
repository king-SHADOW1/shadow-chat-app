import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// Firebase options — fill these after running `flutterfire configure`
/// (see FIREBASE_SETUP.md). The app runs in local mode until then and
/// switches to Firebase automatically once [isFirebaseConfigured] is true.
class DefaultFirebaseOptions {
  static bool get isFirebaseConfigured =>
      _web.apiKey.isNotEmpty && _android.apiKey.isNotEmpty;

  static FirebaseOptions get currentPlatform {
    // flutterfire configure regenerates this file with platform switches.
    // Until then we expose the slots so setup is a paste, not a rewrite.
    return _android.apiKey.isNotEmpty ? _android : _web;
  }

  static const FirebaseOptions web = _web;
  static const FirebaseOptions android = _android;
  static const FirebaseOptions ios = _ios;

  static const FirebaseOptions _web = FirebaseOptions(
    apiKey: '',
    appId: '',
    messagingSenderId: '',
    projectId: '',
    authDomain: '',
    storageBucket: '',
  );

  static const FirebaseOptions _android = FirebaseOptions(
    apiKey: '',
    appId: '',
    messagingSenderId: '',
    projectId: '',
    storageBucket: '',
  );

  static const FirebaseOptions _ios = FirebaseOptions(
    apiKey: '',
    appId: '',
    messagingSenderId: '',
    projectId: '',
    storageBucket: '',
    iosBundleId: 'com.shadowchat.app',
  );
}
