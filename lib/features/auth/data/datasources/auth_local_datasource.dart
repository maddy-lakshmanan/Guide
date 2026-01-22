import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/constants/hive_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/user_profile_model.dart';

/// Local data source for authentication operations using Hive
/// 
/// This class handles all Hive database operations for user profiles
class AuthLocalDataSource {
  late Box<UserProfileModel> _userBox;
  late Box<dynamic> _configBox;
  bool _isInitialized = false;

  /// Initialize the data source by opening Hive boxes
  Future<void> init() async {
    if (_isInitialized) return;
    
    try {
      _userBox = await Hive.openBox<UserProfileModel>(
        HiveConstants.userProfilesBox,
      );
      _configBox = await Hive.openBox<dynamic>(
        HiveConstants.appConfigBox,
      );
      _isInitialized = true;
    } catch (e) {
      throw CacheException(message: 'Failed to initialize auth data source: $e');
    }
  }

  /// Ensure the data source is initialized
  void _ensureInitialized() {
    if (!_isInitialized) {
      throw CacheException(message: 'AuthLocalDataSource not initialized. Call init() first.');
    }
  }

  /// Get user profile by user ID
  UserProfileModel getUserProfile(String userId) {
    _ensureInitialized();
    final user = _userBox.get(userId);
    if (user == null) {
      throw CacheException(message: 'User not found: $userId');
    }
    return user;
  }

  /// Get all user profiles
  List<UserProfileModel> getAllUserProfiles() {
    _ensureInitialized();
    return _userBox.values.toList();
  }

  /// Create a new user profile
  Future<UserProfileModel> createUserProfile(UserProfileModel profile) async {
    _ensureInitialized();
    
    // Check if user already exists
    if (_userBox.containsKey(profile.userId)) {
      throw CacheException(message: 'User already exists: ${profile.userId}');
    }

    try {
      await _userBox.put(profile.userId, profile);
      return profile;
    } catch (e) {
      throw CacheException(message: 'Failed to create user profile: $e');
    }
  }

  /// Update an existing user profile
  Future<UserProfileModel> updateUserProfile(UserProfileModel profile) async {
    _ensureInitialized();
    
    // Check if user exists
    if (!_userBox.containsKey(profile.userId)) {
      throw CacheException(message: 'User not found: ${profile.userId}');
    }

    try {
      await _userBox.put(profile.userId, profile);
      return profile;
    } catch (e) {
      throw CacheException(message: 'Failed to update user profile: $e');
    }
  }

  /// Delete a user profile
  Future<void> deleteUserProfile(String userId) async {
    _ensureInitialized();
    
    if (!_userBox.containsKey(userId)) {
      throw CacheException(message: 'User not found: $userId');
    }

    try {
      await _userBox.delete(userId);
    } catch (e) {
      throw CacheException(message: 'Failed to delete user profile: $e');
    }
  }

  /// Validate user credentials (for demo, checking userName as credential)
  /// 
  /// In production, this would check hashed passwords
  UserProfileModel validateCredentials({
    required String userName,
    required String password,
  }) {
    _ensureInitialized();

    // Find user by username
    final user = _userBox.values.firstWhere(
      (profile) => profile.userName == userName,
      orElse: () => throw AuthenticationException(message: 'Invalid credentials'),
    );

    // For demo: password is "pass" for all users
    // In production, verify hashed password
    if (password != 'pass') {
      throw AuthenticationException(message: 'Invalid credentials');
    }

    return user;
  }

  /// Check if a user exists
  bool userExists(String userId) {
    _ensureInitialized();
    return _userBox.containsKey(userId);
  }

  /// Get the last logged in user ID from config
  String? getLastLoggedInUser() {
    _ensureInitialized();
    return _configBox.get(HiveConstants.keyLastUserId) as String?;
  }

  /// Save the last logged in user ID to config
  Future<void> saveLastLoggedInUser(String userId) async {
    _ensureInitialized();
    try {
      await _configBox.put(HiveConstants.keyLastUserId, userId);
    } catch (e) {
      throw CacheException(message: 'Failed to save last user: $e');
    }
  }

  /// Close the data source
  Future<void> close() async {
    if (_isInitialized) {
      await _userBox.close();
      await _configBox.close();
      _isInitialized = false;
    }
  }
}
