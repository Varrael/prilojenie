import 'package:firebase_auth/firebase_auth.dart';

class AuthFailure implements Exception {
  AuthFailure(this.message);
  final String message;
}

/// Обёртка над Firebase Authentication (вход по email и паролю).
class AuthRepository {
  AuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  Stream<User?> get userChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e.code));
    }
  }

  Future<void> signUp(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e.code));
    }
  }

  Future<void> signOut() => _auth.signOut();

  String _messageFor(String code) => switch (code) {
        'invalid-email' => 'Некорректный email',
        'user-disabled' => 'Аккаунт заблокирован',
        'user-not-found' || 'wrong-password' || 'invalid-credential' =>
          'Неверный email или пароль',
        'email-already-in-use' => 'Этот email уже зарегистрирован',
        'weak-password' => 'Слишком простой пароль (минимум 6 символов)',
        'network-request-failed' => 'Нет подключения к интернету',
        'too-many-requests' => 'Слишком много попыток, попробуй позже',
        _ => 'Ошибка авторизации ($code)',
      };
}
