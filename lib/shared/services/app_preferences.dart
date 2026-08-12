import 'package:shared_preferences/shared_preferences.dart';

/// Application preferences service using SharedPreferences
class AppPreferences {
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userDataKey = 'user_data';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _userIdKey = 'user_id';
  static const String _userEmailKey = 'user_email';
  static const String _userNameKey = 'user_name';
  static const String _userPhoneKey = 'user_phone';
  static const String _userRoleKey = 'user_role';
  static const String _languageKey = 'app_language';
  static const String _hasSelectedLanguageKey = 'has_selected_language';
  static const String _noticeShownTokenKey = 'notice_shown_token';

  static AppPreferences? _instance;
  static AppPreferences get instance => _instance ??= AppPreferences._internal();
  AppPreferences._internal();
  static const String _profileBuilderCompletedKey = 'profile_builder_completed';
  static const String _profileBuilderCompletedUserIdKey =
      'profile_builder_completed_user_id';
  static const String _mustResetPasswordKey = 'must_reset_password';
  static const String _passwordResetDeferredKey = 'password_reset_deferred';

  SharedPreferences? _prefs;

  /// Initialize the token storage
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Store authentication token
  Future<bool> storeToken(String token) async {
    if (_prefs == null) await initialize();
    return await _prefs!.setString(_tokenKey, token);
  }

  /// Get authentication token
  Future<String?> getToken() async {
    if (_prefs == null) await initialize();
    return _prefs!.getString(_tokenKey);
  }

  /// Store refresh token
  Future<bool> storeRefreshToken(String refreshToken) async {
    if (_prefs == null) await initialize();
    return await _prefs!.setString(_refreshTokenKey, refreshToken);
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    if (_prefs == null) await initialize();
    return _prefs!.getString(_refreshTokenKey);
  }

  /// Store preferred language
  Future<bool> storeLanguage(String? languageCode) async {
    if (_prefs == null) await initialize();
    if (languageCode == null) {
      return await _prefs!.remove(_languageKey);
    }
    return await _prefs!.setString(_languageKey, languageCode);
  }

  /// Get preferred language
  Future<String?> getLanguage() async {
    if (_prefs == null) await initialize();
    return _prefs!.getString(_languageKey);
  }

  /// Check if language has been selected for the first time
  Future<bool> hasSelectedLanguage() async {
    if (_prefs == null) await initialize();
    return _prefs!.getBool(_hasSelectedLanguageKey) ?? false;
  }

  /// Set that language has been selected for the first time
  Future<bool> setLanguageSelected(bool selected) async {
    if (_prefs == null) await initialize();
    return await _prefs!.setBool(_hasSelectedLanguageKey, selected);
  }

  /// Store user data as JSON string
  Future<bool> storeUserData(Map<String, dynamic> userData) async {
    if (_prefs == null) await initialize();
    return await _prefs!.setString(_userDataKey, userData.toString());
  }

  /// Get user data
  Future<Map<String, dynamic>?> getUserData() async {
    if (_prefs == null) await initialize();
    final userDataString = _prefs!.getString(_userDataKey);
    if (userDataString == null) return null;

    // Simple parsing - in production, use proper JSON parsing
    try {
      // This is a simplified approach. In production, use jsonEncode/jsonDecode
      return {'raw_data': userDataString};
    } catch (e) {
      return null;
    }
  }

  /// Store individual user fields for quick access
  Future<bool> storeUserFields({
    required String userId,
    required String email,
    required String name,
    required String phone,
    String? role,
  }) async {
    if (_prefs == null) await initialize();

    final results = await Future.wait([
      _prefs!.setString(_userIdKey, userId),
      _prefs!.setString(_userEmailKey, email),
      _prefs!.setString(_userNameKey, name),
      _prefs!.setString(_userPhoneKey, phone),
      if (role != null) _prefs!.setString(_userRoleKey, role),
    ]);

    return results.every((result) => result);
  }

  /// Get user ID
  Future<String?> getUserId() async {
    if (_prefs == null) await initialize();
    return _prefs!.getString(_userIdKey);
  }

  /// Get user email
  Future<String?> getUserEmail() async {
    if (_prefs == null) await initialize();
    return _prefs!.getString(_userEmailKey);
  }

  /// Get user name
  Future<String?> getUserName() async {
    if (_prefs == null) await initialize();
    return _prefs!.getString(_userNameKey);
  }

  /// Get user phone
  Future<String?> getUserPhone() async {
    if (_prefs == null) await initialize();
    return _prefs!.getString(_userPhoneKey);
  }

  /// Get user role
  Future<String?> getUserRole() async {
    if (_prefs == null) await initialize();
    return _prefs!.getString(_userRoleKey);
  }

  /// Set login status
  Future<bool> setLoggedIn(bool isLoggedIn) async {
    if (_prefs == null) await initialize();
    return await _prefs!.setBool(_isLoggedInKey, isLoggedIn);
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    if (_prefs == null) await initialize();
    return _prefs!.getBool(_isLoggedInKey) ?? false;
  }

  /// Clear all stored data (logout)
  Future<bool> clearAll() async {
    if (_prefs == null) await initialize();

    final results = await Future.wait([
      _prefs!.remove(_tokenKey),
      _prefs!.remove(_refreshTokenKey),
      _prefs!.remove(_userDataKey),
      _prefs!.remove(_isLoggedInKey),
      _prefs!.remove(_userIdKey),
      _prefs!.remove(_userEmailKey),
      _prefs!.remove(_userNameKey),
      _prefs!.remove(_userPhoneKey),
      _prefs!.remove(_userRoleKey),
      _prefs!.remove(_profileBuilderCompletedKey),
      _prefs!.remove(_profileBuilderCompletedUserIdKey),
      _prefs!.remove(_noticeShownTokenKey),
      _prefs!.remove(_mustResetPasswordKey),
      _prefs!.remove(_passwordResetDeferredKey),
    ]);

    return results.every((result) => result);
  }

  /// Clear only tokens (keep user data and cache)
  Future<bool> clearTokens() async {
    if (_prefs == null) await initialize();

    final results = await Future.wait([
      _prefs!.remove(_tokenKey),
      _prefs!.remove(_refreshTokenKey),
    ]);

    return results.every((result) => result);
  }

  /// Clear auth data but preserve cache (for logout)
  /// This clears tokens, login status, and user data but keeps app cache intact
  Future<bool> clearAuthData() async {
    if (_prefs == null) await initialize();

    final results = await Future.wait([
      _prefs!.remove(_tokenKey),
      _prefs!.remove(_refreshTokenKey),
      _prefs!.remove(_userDataKey),
      _prefs!.remove(_isLoggedInKey),
      _prefs!.remove(_userIdKey),
      _prefs!.remove(_userEmailKey),
      _prefs!.remove(_userNameKey),
      _prefs!.remove(_userPhoneKey),
      _prefs!.remove(_userRoleKey),
      _prefs!.remove(_profileBuilderCompletedKey),
      _prefs!.remove(_profileBuilderCompletedUserIdKey),
      _prefs!.remove(_noticeShownTokenKey),
      _prefs!.remove(_mustResetPasswordKey),
      _prefs!.remove(_passwordResetDeferredKey),
    ]);

    return results.every((result) => result);
  }

  /// Check if token exists
  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Get all stored keys (for debugging)
  Future<Set<String>> getAllKeys() async {
    if (_prefs == null) await initialize();
    return _prefs!.getKeys();
  }

  /// Store login session data
  Future<bool> storeLoginSession({
    required String token,
    required String userId,
    required String email,
    required String name,
    required String phone,
    String? role,
    String? refreshToken,
    bool mustResetPassword = false,
  }) async {
    if (_prefs == null) await initialize();

    final results = await Future.wait([
      storeToken(token),
      storeUserFields(
        userId: userId,
        email: email,
        name: name,
        phone: phone,
        role: role,
      ),
      setLoggedIn(true),
      _prefs!.remove(_noticeShownTokenKey),
      setMustResetPassword(mustResetPassword),
      setPasswordResetDeferred(false),
      if (mustResetPassword) setProfileBuilderCompleted(false),
      if (refreshToken != null) storeRefreshToken(refreshToken),
    ]);

    return results.every((result) => result);
  }

  Future<bool> setProfileBuilderCompleted(bool completed) async {
    if (_prefs == null) await initialize();
    final userId = await getUserId();

    final results = await Future.wait([
      _prefs!.setBool(_profileBuilderCompletedKey, completed),
      if (completed)
        _prefs!.setString(_profileBuilderCompletedUserIdKey, userId ?? '')
      else
        _prefs!.remove(_profileBuilderCompletedUserIdKey),
    ]);
    return results.every((r) => r);
  }

  Future<bool> isProfileBuilderCompletedForCurrentUser() async {
    if (_prefs == null) await initialize();
    final completed = _prefs!.getBool(_profileBuilderCompletedKey) ?? false;
    if (!completed) return false;

    final currentUserId = await getUserId();
    final completedForUserId = _prefs!.getString(_profileBuilderCompletedUserIdKey);
    if (currentUserId == null || currentUserId.isEmpty) return false;

    return completedForUserId == currentUserId;
  }

  /// Whether notice is already shown for the current auth session/token.
  Future<bool> hasShownNoticeForCurrentSession() async {
    if (_prefs == null) await initialize();
    final token = await getToken();
    if (token == null || token.isEmpty) return false;
    final shownToken = _prefs!.getString(_noticeShownTokenKey);
    return shownToken == token;
  }

  /// Mark notice as shown for the current auth session/token.
  Future<bool> markNoticeShownForCurrentSession() async {
    if (_prefs == null) await initialize();
    final token = await getToken();
    if (token == null || token.isEmpty) return false;
    return _prefs!.setString(_noticeShownTokenKey, token);
  }

  Future<bool> setMustResetPassword(bool value) async {
    if (_prefs == null) await initialize();
    return _prefs!.setBool(_mustResetPasswordKey, value);
  }

  Future<bool> mustResetPassword() async {
    if (_prefs == null) await initialize();
    return _prefs!.getBool(_mustResetPasswordKey) ?? false;
  }

  Future<bool> setPasswordResetDeferred(bool value) async {
    if (_prefs == null) await initialize();
    return _prefs!.setBool(_passwordResetDeferredKey, value);
  }

  Future<bool> isPasswordResetDeferred() async {
    if (_prefs == null) await initialize();
    return _prefs!.getBool(_passwordResetDeferredKey) ?? false;
  }
}
