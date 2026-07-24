import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class AppState extends ChangeNotifier {
  final AuthService authService = AuthService();

  User? user;
  String? businessId;
  String? role; // 'owner' | 'manager' | 'cashier'
  FirestoreService? firestoreService;
  bool loading = true;
  String? error;

  AppState() {
    authService.authStateChanges.listen(_onAuthChanged);
  }

  Future<void> _onAuthChanged(User? newUser) async {
    user = newUser;
    error = null;
    if (newUser == null) {
      businessId = null;
      role = null;
      firestoreService = null;
      loading = false;
      notifyListeners();
      return;
    }
    try {
      final claims = await authService.getTenantClaims(forceRefresh: true);
      businessId = claims['businessId'] as String;
      role = claims['role'] as String? ?? 'cashier';
      firestoreService = FirestoreService(businessId!);
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  bool get isOwnerOrManager => role == 'owner' || role == 'manager';

  Future<void> signOut() => authService.signOut();
}
