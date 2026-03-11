import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:connext_app/core/services/auth_service.dart';
import 'package:connext_app/core/services/user_service.dart';
import 'package:connext_app/core/providers/user_provider.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  final UserProvider _userProvider;
  User? _user;

  User? get firebaseUser => _user;
  bool get isAuthenticated => _user != null;

  AuthProvider(this._userProvider) {
    _init();
  }

  void _init() {
    _authService.authStateChanges.listen((User? user) async {
      _user = user;
      notifyListeners();

      if (user != null) {
        // Ensure Firestore doc exists, then load into provider
        await _userService.upsertUserOnLogin(
          uid: user.uid,
          email: user.email ?? '',
        );
        await _userProvider.loadUserProfile(user.uid);
      } else {
        _userProvider.clear();
      }
    });
  }

  Future<void> signUp({required String email, required String password}) async {
    await _authService.signUp(email: email, password: password);
    // Listener will handle state update
  }

  Future<void> signIn({required String email, required String password}) async {
    await _authService.signIn(email: email, password: password);
    // Listener will handle state update
  }

  Future<void> signOut() async {
    await _authService.signOut();
    // Listener will handle state update
  }
}
