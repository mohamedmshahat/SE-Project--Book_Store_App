import 'package:firebase_auth/firebase_auth.dart';

/// Thin wrapper around Firebase Authentication (email + password).
class AuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  Stream<User?> get authChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<User> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await cred.user!.updateDisplayName(name.trim());
    return cred.user!;
  }

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> logout() => _auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());
}

/// Turns Firebase errors into messages a user can understand.
String authErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'invalid-email' => 'Please enter a valid email address',
      'user-disabled' => 'This account has been disabled',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' =>
        'Wrong email or password',
      'email-already-in-use' => 'This email is already registered',
      'weak-password' => 'Password is too weak (use at least 8 characters)',
      'network-request-failed' => 'No internet connection',
      'too-many-requests' => 'Too many attempts. Try again later',
      _ => error.message ?? 'Authentication failed',
    };
  }
  return 'Something went wrong. Please try again.';
}
