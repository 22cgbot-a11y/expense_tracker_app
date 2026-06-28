import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/db_helper.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ─── Helpers ───────────────────────────────────────────────────────────────

  /// SHA-256 hash of the password.
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ─── Auto Login ────────────────────────────────────────────────────────────

  /// Call this on app start to restore a previously logged-in session.
  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');
    if (userId == null) return false;

    final user = await DBHelper.instance.getUserByEmail(
      prefs.getString('userEmail') ?? '',
    );
    if (user == null || user.id != userId) return false;

    _currentUser = user;
    notifyListeners();
    return true;
  }

  // ─── Sign Up ───────────────────────────────────────────────────────────────

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Check if email already exists
      final existing = await DBHelper.instance.getUserByEmail(email.trim());
      if (existing != null) {
        _errorMessage = 'An account with this email already exists.';
        return false;
      }

      final newUser = User(
        name: name.trim(),
        email: email.trim().toLowerCase(),
        passwordHash: _hashPassword(password),
      );

      final saved = await DBHelper.instance.insertUser(newUser);
      _currentUser = saved;
      await _persistSession(saved);
      return true;
    } catch (e) {
      _errorMessage = 'Sign up failed. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Sign In ───────────────────────────────────────────────────────────────

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user =
          await DBHelper.instance.getUserByEmail(email.trim().toLowerCase());

      if (user == null) {
        _errorMessage = 'No account found with this email.';
        return false;
      }

      if (user.passwordHash != _hashPassword(password)) {
        _errorMessage = 'Incorrect password. Please try again.';
        return false;
      }

      _currentUser = user;
      await _persistSession(user);
      return true;
    } catch (e) {
      _errorMessage = 'Sign in failed. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Sign Out ──────────────────────────────────────────────────────────────

  Future<void> signOut() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    await prefs.remove('userEmail');
    notifyListeners();
  }

  // ─── Session Persistence ───────────────────────────────────────────────────

  Future<void> _persistSession(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('userId', user.id!);
    await prefs.setString('userEmail', user.email);
  }
}
