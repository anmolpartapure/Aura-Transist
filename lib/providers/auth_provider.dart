import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/services/auth_service.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  UserModel? _userModel;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get errorMessage => _errorMessage;

  Stream<User?> get authStateChanges => _authService.authStateChanges;

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await _authService.register(
        name: name,
        email: email,
        password: password,
        role: role,
      );

      _user = credential.user;
      if (_user == null) {
        _errorMessage = 'Unable to create account. Please try again.';
        return false;
      }

      final loaded = await _fetchUserData(_user!.uid);
      return loaded;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Register error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await _authService.signIn(
        email: email,
        password: password,
      );

      _user = credential.user;
      if (_user == null) {
        _errorMessage = 'Unable to sign in. Please try again.';
        return false;
      }

      final loaded = await _fetchUserData(_user!.uid);
      return loaded;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Sign in error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendPasswordResetEmail({
    required String email,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.sendPasswordResetEmail(email: email);
      return true;
    } catch (e) {
      _errorMessage = 'Unable to send password reset email. Please try again.';
      debugPrint('Password reset error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> _fetchUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) {
        _errorMessage = 'No user profile found. Please contact support.';
        return false;
      }

      final data = doc.data();
      if (data == null) {
        _errorMessage = 'Unable to load account information. Please try again.';
        return false;
      }

      final roleValue = data['role'];
      if (roleValue is! String || roleValue.trim().isEmpty) {
        _errorMessage = 'Your account does not have a valid role assigned. Please contact support.';
        return false;
      }

      _userModel = UserModel.fromMap(data);
      return true;
    } catch (e) {
      _errorMessage = 'Unable to load account details. Please try again.';
      debugPrint('Error fetching user data: $e');
      return false;
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.signOut();
      _user = null;
      _userModel = null;
    } catch (e) {
      debugPrint('Sign out error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> reloadUser() async {
    _user = FirebaseAuth.instance.currentUser;
    if (_user == null) {
      return false;
    }

    final loaded = await _fetchUserData(_user!.uid);
    notifyListeners();
    return loaded;
  }
}
