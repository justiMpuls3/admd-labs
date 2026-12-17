import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  static bool _googleInitialized = false;

  static Future<void> initializeGoogle() async {
    if (!_googleInitialized) {
      await GoogleSignIn.instance.initialize();
      _googleInitialized = true;
    }
  }

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> signUp(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw mapAuthError(e.code);
    }
  }

  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw mapAuthError(e.code);
    }
  }

  Future<UserCredential> signInWithGoogle() async {
    await initializeGoogle();
    final account = await GoogleSignIn.instance.authenticate();
    final token = account.authentication.idToken;
    final cred = GoogleAuthProvider.credential(idToken: token);
    return _auth.signInWithCredential(cred);
  }

  Future<void> signOut() async {
    await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }

  AuthException mapAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return AuthException('Invalid email address.');
      case 'weak-password':
        return AuthException('Password must be at least 6 characters.');
      case 'email-already-in-use':
        return AuthException('Could not create account with this email.');
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return AuthException('Invalid email or password.');
      case 'too-many-requests':
        return AuthException('Too many attempts. Try again later.');
      default:
        return AuthException('Authentication failed ($code).');
    }
  }
}