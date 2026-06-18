import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../utils/constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  // ── Email / Password ─────────────────────────────────────────────────────

  Future<User?> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return credential.user;
  }

  Future<User?> signUp(String name, String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user != null) {
      await user.updateDisplayName(name);
      await _firestore.collection(AppConstants.colUsers).doc(user.uid).set({
        'uid': user.uid,
        'name': name,
        'email': email.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'provider': 'email',
      });
    }
    return user;
  }

  // ── Google Sign-In ────────────────────────────────────────────────────────

  Future<User?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; // user cancelled

    final googleAuth = await googleUser.authentication;

    // idToken is null when google-services.json has no oauth_client entries.
    // Fix: ensure Google Sign-In is enabled and SHA-1 fingerprints are registered
    // in Firebase Console for the com.shaurya.legaldiary app, then re-download
    // google-services.json and replace android/app/google-services.json.
    if (googleAuth.idToken == null) {
      throw Exception(
        'Google Sign-In setup incomplete: idToken is null.\n'
        'Steps to fix:\n'
        '1. Firebase Console → Authentication → Sign-in method → enable Google\n'
        '2. Firebase Console → Project Settings → Android app (com.shaurya.legaldiary) → add both SHA-1 fingerprints\n'
        '3. Download the updated google-services.json → replace android/app/google-services.json\n'
        '4. Hot-restart the app',
      );
    }

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final result = await _auth.signInWithCredential(credential);
    final user = result.user;
    if (user != null) await _ensureUserDocument(user, provider: 'google');
    return user;
  }

  // ── Apple Sign-In (iOS only) ──────────────────────────────────────────────

  Future<User?> signInWithApple() async {
    final rawNonce = _generateNonce();
    final nonce = _sha256ofString(rawNonce);

    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: nonce,
    );

    // Apple only delivers full name on first authorisation
    final given = appleCredential.givenName ?? '';
    final family = appleCredential.familyName ?? '';
    final appleDisplayName = '$given $family'.trim();

    final oauthCredential = OAuthProvider('apple.com').credential(
      idToken: appleCredential.identityToken,
      rawNonce: rawNonce,
    );

    final result = await _auth.signInWithCredential(oauthCredential);
    final user = result.user;

    if (user != null) {
      if ((user.displayName == null || user.displayName!.isEmpty) &&
          appleDisplayName.isNotEmpty) {
        await user.updateDisplayName(appleDisplayName);
        await user.reload();
      }
      await _ensureUserDocument(user, provider: 'apple');
    }

    return user;
  }

  // ── Sign Out ──────────────────────────────────────────────────────────────

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // ── Delete Account ────────────────────────────────────────────────────────

  Future<void> deleteAccount(String uid) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _firestore.collection(AppConstants.colUsers).doc(uid).delete();
    await user.delete();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  // Creates the Firestore user document on first social sign-in
  Future<void> _ensureUserDocument(User user, {required String provider}) async {
    final ref = _firestore.collection(AppConstants.colUsers).doc(user.uid);
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({
        'uid': user.uid,
        'name': user.displayName ?? '',
        'email': user.email ?? '',
        if (user.photoURL != null) 'photoUrl': user.photoURL,
        'createdAt': FieldValue.serverTimestamp(),
        'provider': provider,
      });
    }
  }

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
        length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
