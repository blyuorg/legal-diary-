import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthService _service = AuthService();

  AuthStatus _status = AuthStatus.unknown;
  User? _user;
  String? _error;
  bool _loading = false;

  AuthStatus get status => _status;
  User? get user => _user;
  String? get error => _error;
  bool get loading => _loading;
  String get uid => _user?.uid ?? '';
  String get displayName => _user?.displayName ?? _user?.email ?? '';

  AuthProvider() {
    _service.authStateChanges.listen((user) {
      _user = user;
      _status = user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
      notifyListeners();
    });
  }

  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    _error = null;
    try {
      await _service.signIn(email, password);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _friendlyError(e.code);
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signUp(String name, String email, String password) async {
    _setLoading(true);
    _error = null;
    try {
      await _service.signUp(name, email, password);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _friendlyError(e.code);
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    _error = null;
    try {
      final user = await _service.signInWithGoogle();
      if (user == null) return false; // user cancelled — not an error
      return true;
    } on PlatformException catch (e) {
      // Errors thrown by the google_sign_in native plugin
      switch (e.code) {
        case 'sign_in_canceled':
        case 'canceled':
          return false; // user cancelled — not an error
        case 'network_error':
          _error = 'No internet connection. Please try again.';
        case 'sign_in_failed':
          _error = 'Google Sign-In failed (DEVELOPER_ERROR). '
              'Add SHA-1 fingerprint to Firebase Console and re-download google-services.json.';
        default:
          _error = 'Google error [${e.code}]: ${e.message ?? "unknown"}';
      }
      notifyListeners();
      return false;
    } on FirebaseAuthException catch (e) {
      _error = _friendlyError(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      // Show the real message — helps diagnose setup issues (e.g. null idToken)
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signInWithApple() async {
    _setLoading(true);
    _error = null;
    try {
      final user = await _service.signInWithApple();
      if (user == null) return false; // user cancelled — not an error
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _friendlyError(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('cancel') || msg.contains('aborted')) {
        return false; // user cancelled — not an error
      }
      _error = 'Apple Sign-In failed. Please try again.';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    await _service.signOut();
  }

  Future<bool> deleteAccount() async {
    _setLoading(true);
    _error = null;
    try {
      await _service.deleteAccount(uid);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = e.code == 'requires-recent-login'
          ? 'Please sign out and sign in again before deleting your account.'
          : _friendlyError(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool val) {
    _loading = val;
    notifyListeners();
  }

  String _friendlyError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'An error occurred. Please try again.';
    }
  }
}
