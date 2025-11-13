import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';
import 'storage_service.dart';

class User {
  final String id;
  final String email;
  final String name;
  final String? profileImageUrl;
  final String? bio;
  final DateTime createdAt;

  User({
    required this.id,
    required this.email,
    required this.name,
    this.profileImageUrl,
    this.bio,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'profileImageUrl': profileImageUrl,
      'bio': bio,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      profileImageUrl: json['profileImageUrl'],
      bio: json['bio'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static const String _userKey = 'current_user';
  static const String _usersKey = 'registered_users';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _tokensKey = 'user_tokens';

  User? _currentUser;
  final Uuid _uuid = Uuid();
  final StorageService _storageService = StorageService();

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  Future<void> initialize() async {
    final session = await _storageService.getUserSession();
    if (session != null) {
      final users = await _storageService.loadUsersData();
      final userData = users[session['email']];
      if (userData != null) {
        _currentUser = User.fromJson(userData['user']);
      }
    }
  }


  Future<AuthResult> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      if (!_isValidEmail(email)) {
        return AuthResult.failure('Please enter a valid email address');
      }

      if (!_isValidPassword(password)) {
        return AuthResult.failure(
          'Password must be at least 8 characters with uppercase, lowercase, and number'
        );
      }

      if (name.trim().length < 2) {
        return AuthResult.failure('Name must be at least 2 characters long');
      }

      final users = await _storageService.loadUsersData();

      print('📊 Total users: ${users.length}');

      if (users.containsKey(email.toLowerCase())) {
        return AuthResult.failure('An account with this email already exists');
      }

      final hashedPassword = _hashPassword(password);
      final user = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        email: email.toLowerCase(),
        name: name.trim(),
        createdAt: DateTime.now(),
      );

      final token = _storageService.generateAuthToken(email);

      users[email.toLowerCase()] = {
        'user': user.toJson(),
        'password': hashedPassword,
      };

      await _storageService.saveUsersData(users);
      await _storageService.saveAuthToken(token);
      await _storageService.saveUserSession(user.email, user.name);
      await _setCurrentUser(user);

      print('💾 User session saved: ${user.email}');
      print('🔐 Auth token generated and stored: $token');
      print('✅ User registered successfully: ${user.email}');
      print('🔐 Generated token: $token');

      return AuthResult.success(user);
    } catch (e) {
      return AuthResult.failure('Failed to create account. Please try again.');
    }
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      if (!_isValidEmail(email)) {
        return AuthResult.failure('Please enter a valid email address');
      }

      if (password.isEmpty) {
        return AuthResult.failure('Please enter your password');
      }

      final users = await _storageService.loadUsersData();

      final userData = users[email.toLowerCase()];
      if (userData == null) {
        return AuthResult.failure('No account found with this email');
      }

      final hashedPassword = _hashPassword(password);
      if (userData['password'] != hashedPassword) {
        return AuthResult.failure('Incorrect password');
      }

      final user = User.fromJson(userData['user']);
      await _setCurrentUser(user);
      await _storageService.saveUserSession(user.email, user.name);

      return AuthResult.success(user);
    } catch (e) {
      return AuthResult.failure('Failed to sign in. Please try again.');
    }
  }

  Future<void> signOut() async {
    try {
      await _storageService.clearAuthToken();
      await _storageService.clearUserSession();
      _currentUser = null;
    } catch (e) {
      // Handle error silently for sign out
    }
  }

  Future<AuthResult> updateProfile({
    String? name,
    String? profileImageUrl,
    String? bio,
  }) async {
    try {
      if (_currentUser == null) {
        return AuthResult.failure('No user logged in');
      }

      if (name != null && name.trim().length < 2) {
        return AuthResult.failure('Name must be at least 2 characters long');
      }

      final updatedUser = User(
        id: _currentUser!.id,
        email: _currentUser!.email,
        name: name?.trim() ?? _currentUser!.name,
        profileImageUrl: profileImageUrl ?? _currentUser!.profileImageUrl,
        bio: bio?.trim() ?? _currentUser!.bio,
        createdAt: _currentUser!.createdAt,
      );

      final users = await _storageService.loadUsersData();

      if (users.containsKey(_currentUser!.email)) {
        users[_currentUser!.email]['user'] = updatedUser.toJson();
        await _storageService.saveUsersData(users);
      }

      await _setCurrentUser(updatedUser);
      await _storageService.saveUserSession(updatedUser.email, updatedUser.name);
      return AuthResult.success(updatedUser);
    } catch (e) {
      return AuthResult.failure('Failed to update profile. Please try again.');
    }
  }

  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      if (_currentUser == null) {
        return AuthResult.failure('No user logged in');
      }

      if (!_isValidPassword(newPassword)) {
        return AuthResult.failure(
          'Password must be at least 8 characters with uppercase, lowercase, and number'
        );
      }

      final users = await _storageService.loadUsersData();

      final userData = users[_currentUser!.email];
      if (userData == null) {
        return AuthResult.failure('User data not found');
      }

      final currentHashedPassword = _hashPassword(currentPassword);
      if (userData['password'] != currentHashedPassword) {
        return AuthResult.failure('Current password is incorrect');
      }

      userData['password'] = _hashPassword(newPassword);
      await _storageService.saveUsersData(users);

      return AuthResult.success(_currentUser!);
    } catch (e) {
      return AuthResult.failure('Failed to change password. Please try again.');
    }
  }

  Future<void> _setCurrentUser(User user) async {
    await _storageService.saveUserSession(user.email, user.name);
    _currentUser = user;
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  bool _isValidPassword(String password) {
    if (password.length < 8) return false;
    if (!password.contains(RegExp(r'[A-Z]'))) return false;
    if (!password.contains(RegExp(r'[a-z]'))) return false;
    if (!password.contains(RegExp(r'[0-9]'))) return false;
    return true;
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password + 'flavorverse_salt');
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  double getPasswordStrength(String password) {
    double strength = 0.0;
    
    if (password.length >= 8) strength += 0.2;
    if (password.length >= 12) strength += 0.1;
    if (password.contains(RegExp(r'[A-Z]'))) strength += 0.2;
    if (password.contains(RegExp(r'[a-z]'))) strength += 0.2;
    if (password.contains(RegExp(r'[0-9]'))) strength += 0.2;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength += 0.1;
    
    return strength.clamp(0.0, 1.0);
  }

  String getPasswordStrengthText(double strength) {
    if (strength < 0.3) return 'Weak';
    if (strength < 0.6) return 'Medium';
    if (strength < 0.8) return 'Strong';
    return 'Very Strong';
  }

  Color getPasswordStrengthColor(double strength) {
    if (strength < 0.3) return const Color(0xFFFF5252);
    if (strength < 0.6) return const Color(0xFFFFAB40);
    if (strength < 0.8) return const Color(0xFF66BB6A);
    return const Color(0xFF4CAF50);
  }

  Future<void> printAllUsers() async {
    await _storageService.exportAllData();
  }

  Future<void> printAllTokens() async {
    final token = await _storageService.getAuthToken();
    if (token != null) {
      print('🔐 Stored Token in Secure Storage: $token');
    } else {
      print('🔐 No token stored');
    }
  }
}

class AuthResult {
  final bool isSuccess;
  final String? errorMessage;
  final User? user;

  AuthResult._({
    required this.isSuccess,
    this.errorMessage,
    this.user,
  });

  factory AuthResult.success(User user) {
    return AuthResult._(
      isSuccess: true,
      user: user,
    );
  }

  factory AuthResult.failure(String errorMessage) {
    return AuthResult._(
      isSuccess: false,
      errorMessage: errorMessage,
    );
  }
}
