import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../utils/constants.dart';
import 'mock_data.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  String? _token;
  bool _loading = false;

  UserModel? get user => _user;
  String? get token => _token;
  bool get loading => _loading;
  bool get isLoggedIn => _user != null && _token != null;

  // Get saved credentials for login
  static Future<Map<String, String?>> getSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'email': prefs.getString(AppConstants.savedEmailKey),
      'password': prefs.getString(AppConstants.savedPasswordKey),
    };
  }

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(AppConstants.tokenKey);
    final userJson = prefs.getString(AppConstants.userKey);
    if (_token != null && userJson != null) {
      _user = UserModel.fromJson(jsonDecode(userJson));
      notifyListeners();
    }
  }

  Future<String?> login(String email, String password) async {
    _loading = true;
    notifyListeners();

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      // Mock authentication - check against demo users
      final validUsers = MockData.users;
      final matchedUser = validUsers.firstWhere(
        (u) => u.email.toLowerCase() == email.toLowerCase(),
        orElse: () => throw Exception('Invalid email or password'),
      );

      // For demo, accept any password
      if (password.isEmpty) {
        throw Exception('Password is required');
      }

      _token = 'demo_token_${matchedUser.id}';
      _user = matchedUser;
      await _persist();
      return null; // success
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> register(Map<String, dynamic> data) async {
    _loading = true;
    notifyListeners();

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      // For demo, create a new user with the provided data
      final newUser = UserModel(
        id: MockData.users.length + 1,
        name: data['name'] ?? '',
        email: data['email'] ?? '',
        role: data['role'] ?? 'tenant',
        phone: data['phone'],
        unit: data['unit'],
        landlordId: data['landlord_id'],
      );

      _token = 'demo_token_${newUser.id}';
      _user = newUser;

      // Save credentials for auto-fill on login
      await _saveCredentials(data['email'] ?? '', data['password'] ?? '');
      await _persist();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _user = null;
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userKey);
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, _token!);
    await prefs.setString(AppConstants.userKey, jsonEncode(_user!.toJson()));
  }

  Future<void> _saveCredentials(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.savedEmailKey, email);
    await prefs.setString(AppConstants.savedPasswordKey, password);
  }

  // Public method to save credentials from login screen
  Future<void> saveCredentials(String email, String password) async {
    await _saveCredentials(email, password);
  }
}
