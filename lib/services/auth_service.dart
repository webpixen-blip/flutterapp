import 'package:firebase_auth/firebase_auth.dart';

/// Wraps Firebase Auth and exposes the tenant context (businessId, role)
/// resolved from Custom Claims set by your Cloud Functions — never trust
/// a client-supplied businessId.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() => _auth.signOut();

  /// Forces a refresh of the ID token so newly-set custom claims
  /// (e.g. right after an invite-token registration) are picked up.
  Future<Map<String, dynamic>> getTenantClaims({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No authenticated user');
    final result = await user.getIdTokenResult(forceRefresh);
    final claims = result.claims ?? {};
    if (claims['businessId'] == null) {
      throw StateError(
        'No businessId claim on this account. Ensure the invite-registration '
        'Cloud Function sets custom claims before first sign-in.',
      );
    }
    return claims;
  }
}
