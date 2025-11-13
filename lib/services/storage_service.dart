import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';

class StorageService {
  static const String _usersFileName = 'recipe_book_users.json';
  static const String _authTokenKey = 'auth_token';
  static const String _userSessionKey = 'user_session';

  // Secure storage instance for sensitive data like tokens
  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  // Get external storage directory
  Future<Directory> _getExternalDirectory() async {
    try {
      // Try to get external storage directory first (for Android)
      final externalDir = await getExternalStorageDirectory();
      if (externalDir != null) {
        return externalDir;
      }
    } catch (e) {
      print('External storage not available, using application documents: $e');
    }

    // Fallback to application documents directory
    return await getApplicationDocumentsDirectory();
  }

  // Get the users data file path
  Future<File> _getUsersFile() async {
    final directory = await _getExternalDirectory();
    final appDir = Directory('${directory.path}/RecipeBook');
    if (!await appDir.exists()) {
      await appDir.create(recursive: true);
    }
    return File('${appDir.path}/$_usersFileName');
  }

  // Save users data to external file
  Future<void> saveUsersData(Map<String, dynamic> usersData) async {
    try {
      final file = await _getUsersFile();
      final jsonData = jsonEncode(usersData);
      await file.writeAsString(jsonData);
      print('✅ User data saved to external storage: ${file.path}');
      print('📊 Total users: ${usersData.length}');
    } catch (e) {
      print('❌ Error saving users data: $e');
      throw Exception('Failed to save user data');
    }
  }

  // Load users data from external file
  Future<Map<String, dynamic>> loadUsersData() async {
    try {
      final file = await _getUsersFile();
      if (!await file.exists()) {
        print('📄 Users file does not exist, creating new one');
        final emptyUsers = await _createDemoUserIfNeeded({});
        await saveUsersData(emptyUsers);
        return emptyUsers;
      }

      final jsonData = await file.readAsString();
      final usersData = Map<String, dynamic>.from(jsonDecode(jsonData));
      print('✅ User data loaded from external storage: ${file.path}');
      print('📊 Total users loaded: ${usersData.length}');

      // Ensure demo user exists
      final usersWithDemo = await _createDemoUserIfNeeded(usersData);
      if (usersWithDemo.length != usersData.length) {
        await saveUsersData(usersWithDemo);
      }

      return usersWithDemo;
    } catch (e) {
      print('❌ Error loading users data: $e');
      final emptyUsers = await _createDemoUserIfNeeded({});
      await saveUsersData(emptyUsers);
      return emptyUsers;
    }
  }

  Future<Map<String, dynamic>> _createDemoUserIfNeeded(Map<String, dynamic> usersData) async {
    if (!usersData.containsKey('demo@recipebook.com')) {
      print('👤 Creating demo user...');
      usersData['demo@recipebook.com'] = {
        'name': 'Demo User',
        'passwordHash': _hashPassword('Demo123!'),
        'createdAt': DateTime.now().toIso8601String(),
      };
      print('✅ Demo user created: demo@recipebook.com');
    }
    return usersData;
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password + 'recipe_book_salt');
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Save auth token to secure storage
  Future<void> saveAuthToken(String token) async {
    await _secureStorage.write(key: _authTokenKey, value: token);
    print('🔐 Auth token generated and stored: $token');
  }

  // Get auth token from secure storage
  Future<String?> getAuthToken() async {
    return await _secureStorage.read(key: _authTokenKey);
  }

  // Clear auth token
  Future<void> clearAuthToken() async {
    await _secureStorage.delete(key: _authTokenKey);
    print('🗑️ Auth token cleared');
  }

  // Save user session data
  Future<void> saveUserSession(String email, String name) async {
    final sessionData = {
      'email': email,
      'name': name,
      'loginTime': DateTime.now().toIso8601String(),
    };
    await _secureStorage.write(key: _userSessionKey, value: jsonEncode(sessionData));
    print('💾 User session saved: $email');
  }

  // Get user session data
  Future<Map<String, dynamic>?> getUserSession() async {
    final sessionJson = await _secureStorage.read(key: _userSessionKey);
    if (sessionJson != null) {
      return Map<String, dynamic>.from(jsonDecode(sessionJson));
    }
    return null;
  }

  // Clear user session
  Future<void> clearUserSession() async {
    await _secureStorage.delete(key: _userSessionKey);
    print('🗑️ User session cleared');
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getAuthToken();
    return token != null && token.isNotEmpty;
  }

  // Get current user email
  Future<String?> getCurrentUserEmail() async {
    final session = await getUserSession();
    return session?['email'];
  }

  // Get current user name
  Future<String?> getCurrentUserName() async {
    final session = await getUserSession();
    return session?['name'];
  }

  // Generate auth token
  String generateAuthToken(String email) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final payload = '$email:$timestamp';
    final bytes = utf8.encode(payload + 'recipe_book_jwt_secret');
    final digest = sha256.convert(bytes);
    return 'rb_${digest.toString().substring(0, 32)}';
  }

  // Export all data for debugging
  Future<void> exportAllData() async {
    print('🔍 === RECIPE BOOK DATA EXPORT ===');

    try {
      // Show storage locations
      final usersFile = await _getUsersFile();
      print('📁 User Data Storage Location: ${usersFile.path}');
      print('🔒 Token/Session Storage: FlutterSecureStorage (encrypted internal storage)');

      // Export users data
      final usersData = await loadUsersData();
      print('📋 Users Data:');
      usersData.forEach((email, userData) {
        print('  Email: $email');
        print('  Name: ${(userData as Map)['name']}');
        print('  Created: ${(userData as Map)['createdAt']}');
        print('  Has Password: ${((userData as Map)['passwordHash'] as String).isNotEmpty}');
        print('  ---');
      });

      // Export session data
      final session = await getUserSession();
      if (session != null) {
        print('🔐 Current Session:');
        print('  Email: ${session['email']}');
        print('  Name: ${session['name']}');
        print('  Login Time: ${session['loginTime']}');
      } else {
        print('🔐 No active session');
      }

      // Export auth token
      final token = await getAuthToken();
      if (token != null) {
        print('🎫 Auth Token: $token');
      } else {
        print('🎫 No auth token');
      }

      print('🔍 === END DATA EXPORT ===');

    } catch (e) {
      print('❌ Error exporting data: $e');
    }
  }
}