import 'package:shared_preferences/shared_preferences.dart';

class ServerConfigService {
  static const String _serverUrlKey = 'server_url';
  static const String _debugModeKey = 'debug_mode';

  // Default values - configure your own Flask backend URL
  static const String _defaultServerUrl =
      'https://your-server.example.com/api/v1/entry/validate/';

  static String? _cachedServerUrl;
  static bool? _cachedDebugMode;

  // Get server URL
  static Future<String> getServerUrl() async {
    if (_cachedServerUrl != null) return _cachedServerUrl!;

    final prefs = await SharedPreferences.getInstance();
    _cachedServerUrl = prefs.getString(_serverUrlKey) ?? _defaultServerUrl;
    return _cachedServerUrl!;
  }

  // Set server URL
  static Future<void> setServerUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_serverUrlKey, url);
    _cachedServerUrl = url;
  }

  // Get debug mode status
  static Future<bool> getDebugMode() async {
    if (_cachedDebugMode != null) return _cachedDebugMode!;

    final prefs = await SharedPreferences.getInstance();
    _cachedDebugMode = prefs.getBool(_debugModeKey) ?? false;
    return _cachedDebugMode!;
  }

  // Set debug mode
  static Future<void> setDebugMode(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_debugModeKey, enabled);
    _cachedDebugMode = enabled;
  }

  // Reset to defaults
  static Future<void> resetToDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_serverUrlKey);
    await prefs.remove(_debugModeKey);

    // Clear cache
    _cachedServerUrl = null;
    _cachedDebugMode = null;
  }

  // Get all current settings
  static Future<Map<String, dynamic>> getAllSettings() async {
    return {
      'serverUrl': await getServerUrl(),
      'debugMode': await getDebugMode(),
    };
  }
}
