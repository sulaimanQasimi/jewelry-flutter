import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../services/auth_service.dart';
import '../services/api_client.dart';
import '../services/password_helper.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final DatabaseHelper _db = DatabaseHelper();
  ApiClient? _apiClient;

  ApiClient get apiClient {
    _apiClient ??= ApiClient(_authService);
    return _apiClient!;
  }

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> isLoggedIn() async {
    final token = await _authService.getToken();
    return token != null && token.isNotEmpty;
  }

  Future<bool> login(String emailOrUsername, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await _db.findUserByEmailOrUsername(emailOrUsername);
      if (user == null) {
        _error = 'کاربری با این ایمیل یا نام کاربری یافت نشد';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      final storedHash = user['password_hash'] as String?;
      if (storedHash == null || !PasswordHelper.verifyPassword(password, storedHash)) {
        _error = 'رمز عبور نادرست است';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      final userId = user['id']?.toString();
      final name = user['name']?.toString() ?? user['email']?.toString() ?? '';
      final role = user['role']?.toString() ?? 'user';
      await _authService.saveToken(
        'local_$userId',
        userId: userId,
        name: name,
        role: role,
      );
      _isLoading = false;
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'خطا در ورود';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sign up a new user (stored in SQLite).
  Future<bool> signUp({
    required String email,
    String? username,
    required String password,
    String? name,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final existing = await _db.findUserByEmailOrUsername(email);
      if (existing != null) {
        _error = 'این ایمیل یا نام کاربری قبلاً ثبت شده است';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      if (username != null && username.trim().isNotEmpty) {
        final byUsername = await _db.findUserByEmailOrUsername(username);
        if (byUsername != null) {
          _error = 'این نام کاربری قبلاً ثبت شده است';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      }
      final passwordHash = PasswordHelper.hashPassword(password);
      await _db.insertUser(
        email: email,
        username: username?.trim().isEmpty == true ? null : username,
        passwordHash: passwordHash,
        name: name,
      );
      _isLoading = false;
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'خطا در ثبت نام';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _apiClient = null;
    notifyListeners();
  }

  void setUnauthorizedCallback(VoidCallback callback) {
    _authService.onUnauthorized = callback;
  }
}
