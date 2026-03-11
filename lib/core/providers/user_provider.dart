import 'package:flutter/foundation.dart';
import 'package:connext_app/core/models/user_model.dart';
import 'package:connext_app/core/services/user_service.dart';

class UserProvider extends ChangeNotifier {
  final UserService _userService = UserService();
  UserModel? _userModel;
  bool _isLoading = false;

  UserModel? get user => _userModel;
  bool get isLoading => _isLoading;
  bool get isProfileComplete =>
      _userModel != null && _userModel!.conditions.isNotEmpty;
  List<String> get conditions => _userModel?.conditions ?? [];
  bool get isAdmin => _userModel?.role == 'admin';

  Future<void> loadUserProfile(String uid) async {
    if (_isLoading) return;

    _isLoading = true;
    notifyListeners();

    try {
      _userModel = await _userService.fetchUserProfile(uid);
    } catch (e) {
      debugPrint('Error loading user profile: $e');
      _userModel = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createUserProfile({
    required String uid,
    required String name,
    required String email,
    List<String> conditions = const [],
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _userService.createUserProfile(
        uid: uid,
        name: name,
        email: email,
        conditions: conditions,
      );
      await loadUserProfile(uid);
    } catch (e) {
      debugPrint('Error creating user profile: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateConditions(String uid, List<String> ids) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _userService.updateConditions(uid, ids);
      // Fetch updated profile to refresh state
      _userModel = await _userService.fetchUserProfile(uid);
    } catch (e) {
      debugPrint('Error updating conditions: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _userModel = null;
    _isLoading = false;
    notifyListeners();
  }
}

