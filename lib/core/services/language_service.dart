import 'package:shared_preferences/shared_preferences.dart';

/// Service to manage language selection state
class LanguageService {
  static const String _hasSelectedLanguageKey = 'has_selected_language';

  // Singleton instance
  static final LanguageService _instance = LanguageService._internal();
  factory LanguageService() => _instance;
  LanguageService._internal();

  static LanguageService get instance => _instance;

  // Cached SharedPreferences instance
  SharedPreferences? _prefs;

  // In-memory cache
  bool? _cachedValue;

  /// Initialize SharedPreferences (call once at app startup)
  Future<void> initialize() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      _cachedValue = _prefs!.getBool(_hasSelectedLanguageKey);
    } catch (e) {
      _cachedValue = null;
    }
  }

  /// Get SharedPreferences instance
  Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  /// Check if user has selected language (optimized with cache)
  Future<bool> hasSelectedLanguage() async {
    try {
      if (_cachedValue != null) {
        return _cachedValue!;
      }
      final prefs = await _getPrefs();
      _cachedValue = prefs.getBool(_hasSelectedLanguageKey) ?? false;
      return _cachedValue!;
    } catch (e) {
      return false;
    }
  }

  /// Mark language as selected
  Future<bool> setLanguageSelected() async {
    try {
      final prefs = await _getPrefs();
      final success = await prefs.setBool(_hasSelectedLanguageKey, true);
      if (success) {
        _cachedValue = true;
      }
      return success;
    } catch (e) {
      return false;
    }
  }
}
