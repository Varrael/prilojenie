import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Публичные тестовые идентификаторы для локального Authentication Emulator.
/// Для облачного проекта этот файл генерируется через flutterfire configure.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    final platform = kIsWeb
        ? 'web'
        : defaultTargetPlatform == TargetPlatform.iOS
            ? 'ios'
            : 'android';
    return FirebaseOptions(
      apiKey: 'AIzaSyDemoMoodHabitsLocalEmulator000000',
      appId: '1:1234567890:$platform:0123456789abcdef',
      messagingSenderId: '1234567890',
      projectId: 'demo-mood-habits',
      authDomain: 'demo-mood-habits.firebaseapp.com',
      iosBundleId: 'com.example.moodHabits',
    );
  }
}
