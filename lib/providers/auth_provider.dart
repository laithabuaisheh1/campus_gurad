import 'package:campus_guard/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  String? _errorMessage;
  UserModel? _userModel; // "supervisor" or "guard"
  User? _currentUser;

  // ── Getters ───────────────────────────────────────────────
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserModel? get userModel => _userModel;
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isSupervisor => _userModel?.isSupervisor ?? false;
  bool get isGuard => _userModel?.isGuard ?? false;
  String? get userName => _userModel?.name;
  String? get nationalId => _userModel?.nationalId;
  // ── Login ─────────────────────────────────────────────────
  Future<void> login({required String email, required String password}) async {
    _setLoading(true);
    _clearError();

    try {
      final credential = await _authService.login(
        email: email,
        password: password,
      );

      _currentUser = credential.user;

      // Fetch role from Firestore
      if (_currentUser != null) {
        final data = await _authService.getUserData(_currentUser!.uid);

        if (data != null) {
          _userModel = UserModel.fromMap(_currentUser!.uid, data);
        } else {
          _errorMessage = 'User data not found.';
          await _authService.logout();
          _currentUser = null;
        }
      }
    } on FirebaseAuthException catch (e) {
      _errorMessage = _authService.getErrorMessage(e);
      _currentUser = null;
      _userModel = null;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
      _currentUser = null;
      _userModel = null;
    } finally {
      _setLoading(false);
    }
  }

  // ── Send password reset ───────────────────────────────────
  Future<void> sendPasswordReset(String email) async {
    try {
      await _authService.sendPasswordReset(email);
    } catch (e) {
      _errorMessage = 'Failed to send reset email. Please try again.';
      notifyListeners();
    }
  }

  // ── Logout ────────────────────────────────────────────────
  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    _userModel = null;
    _errorMessage = null;
    notifyListeners();
  }

  // ── Check auth state on app start ────────────────────────
  Future<void> checkAuthState() async {
    final user = _authService.currentUser;
    if (user != null) {
      _currentUser = user;
      final data = await _authService.getUserData(user.uid);

      if (data != null) {
        _userModel = UserModel.fromMap(user.uid, data);
      }
      notifyListeners();
    }
  }

  // ── Helpers ───────────────────────────────────────────────
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}
