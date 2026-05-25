/// Authentication state provider
library;

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  User? _firebaseUser;
  UserModel? _userModel;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  User? get firebaseUser => _firebaseUser;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _firebaseUser != null;
  bool get isAuthenticated => _firebaseUser != null;
  String? get errorMessage => _errorMessage;
  String get displayName => _userModel?.name ?? _firebaseUser?.displayName ?? 'User';
  bool get isAdmin => _userModel?.isAdmin ?? false;
  String? get uid => _firebaseUser?.uid;

  AuthProvider() {
    // Listen to auth state changes
    _authService.authStateChanges.listen((user) async {
      _firebaseUser = user;
      if (user != null) {
        await _loadUserData(user.uid);
      } else {
        _userModel = null;
      }
      notifyListeners();
    });
  }

  /// Load user data from Firestore
  Future<void> _loadUserData(String uid) async {
    try {
      _userModel = await _firestoreService.getUser(uid);
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  /// Sign up with email
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final user = await _authService.signUpWithEmail(
        email: email,
        password: password,
      );
      if (user != null) {
        await _authService.updateDisplayName(name);
        // Save user to Firestore
        final userModel = UserModel(
          uid: user.uid,
          name: name,
          email: email,
        );
        await _firestoreService.saveUser(userModel);
        _userModel = userModel;
        _firebaseUser = user;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Sign in with email
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final user = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      if (user != null) {
        await _loadUserData(user.uid);
        _firebaseUser = user;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    _clearError();
    try {
      final user = await _authService.signInWithGoogle();
      if (user != null) {
        // Check if user exists in Firestore
        final existingUser = await _firestoreService.getUser(user.uid);
        if (existingUser == null) {
          final userModel = UserModel(
            uid: user.uid,
            name: user.displayName ?? 'User',
            email: user.email ?? '',
            photoUrl: user.photoURL,
          );
          await _firestoreService.saveUser(userModel);
          _userModel = userModel;
        } else {
          _userModel = existingUser;
        }
        _firebaseUser = user;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Reset password
  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    _clearError();
    try {
      await _authService.resetPassword(email);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Update profile
  Future<bool> updateProfile({String? name, String? phone, String? location, String? photoUrl}) async {
    _setLoading(true);
    _clearError();
    try {
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (phone != null) updates['phone'] = phone;
      if (location != null) updates['location'] = location;
      if (photoUrl != null) updates['photoUrl'] = photoUrl;

      if (updates.isNotEmpty && _firebaseUser != null) {
        await _firestoreService.updateUser(_firebaseUser!.uid, updates);
        if (name != null) await _authService.updateDisplayName(name);
        await _loadUserData(_firebaseUser!.uid);
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Change password
  Future<bool> changePassword(String newPassword) async {
    _setLoading(true);
    _clearError();
    try {
      await _authService.updatePassword(newPassword);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _authService.signOut();
    _firebaseUser = null;
    _userModel = null;
    notifyListeners();
  }

  /// Refresh user data from Firestore (e.g., after role change)
  Future<void> refreshUser() async {
    if (_firebaseUser != null) {
      await _loadUserData(_firebaseUser!.uid);
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
