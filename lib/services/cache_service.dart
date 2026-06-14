import 'package:shared_preferences/shared_preferences.dart';
import '../models/iot_device.dart';
import '../utils/constants.dart';

class CacheService {
  final SharedPreferences _prefs;

  CacheService(this._prefs);

  // ─── Device Cache ─────────────────────────────────────────────

  /// Cache the list of IoT devices as JSON string
  Future<void> cacheDevices(List<IoTDevice> devices) async {
    final jsonString = IoTDevice.toJsonList(devices);
    await _prefs.setString(CacheKeys.cachedDevices, jsonString);
    await saveLastRefreshTime(DateTime.now());
  }

  /// Get cached devices (returns empty list if no cache)
  List<IoTDevice> getCachedDevices() {
    final jsonString = _prefs.getString(CacheKeys.cachedDevices);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    try {
      return IoTDevice.fromJsonList(jsonString);
    } catch (e) {
      return [];
    }
  }

  /// Check if cache exists
  bool hasCachedDevices() {
    return _prefs.containsKey(CacheKeys.cachedDevices) &&
        (_prefs.getString(CacheKeys.cachedDevices)?.isNotEmpty ?? false);
  }

  // ─── Username ─────────────────────────────────────────────────

  Future<void> saveUsername(String username) async {
    await _prefs.setString(CacheKeys.username, username);
  }

  String getUsername() {
    return _prefs.getString(CacheKeys.username) ?? AppStrings.defaultUsername;
  }

  // ─── Theme Mode ───────────────────────────────────────────────

  Future<void> saveThemeMode(bool isDarkMode) async {
    await _prefs.setBool(CacheKeys.isDarkMode, isDarkMode);
  }

  bool getThemeMode() {
    return _prefs.getBool(CacheKeys.isDarkMode) ?? false;
  }

  // ─── Last Refresh Info ────────────────────────────────────────

  Future<void> saveLastRefreshTime(DateTime time) async {
    await _prefs.setString(CacheKeys.lastRefreshTime, time.toIso8601String());
  }

  DateTime? getLastRefreshTime() {
    final timeString = _prefs.getString(CacheKeys.lastRefreshTime);
    if (timeString == null) return null;
    try {
      return DateTime.parse(timeString);
    } catch (e) {
      return null;
    }
  }

  Future<void> saveLastRefreshSource(String source) async {
    await _prefs.setString(CacheKeys.lastRefreshSource, source);
  }

  String getLastRefreshSource() {
    return _prefs.getString(CacheKeys.lastRefreshSource) ?? AppStrings.noData;
  }

  // ─── Login Status ─────────────────────────────────────────────

  Future<void> saveLoginStatus(bool isLoggedIn) async {
    await _prefs.setBool(CacheKeys.isLoggedIn, isLoggedIn);
  }

  bool getLoginStatus() {
    return _prefs.getBool(CacheKeys.isLoggedIn) ?? false;
  }

  // ─── Clear ────────────────────────────────────────────────────

  Future<void> clearCache() async {
    await _prefs.remove(CacheKeys.cachedDevices);
    await _prefs.remove(CacheKeys.lastRefreshTime);
    await _prefs.remove(CacheKeys.lastRefreshSource);
  }

  Future<void> logout() async {
    await saveLoginStatus(false);
    await clearCache();
    await _prefs.remove(CacheKeys.username);
  }

  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
