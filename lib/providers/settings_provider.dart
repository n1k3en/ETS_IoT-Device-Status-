import 'package:flutter/material.dart';
import '../services/cache_service.dart';
import '../utils/constants.dart';

class SettingsProvider extends ChangeNotifier {
  final CacheService _cacheService;

  late String _username;
  late bool _isDarkMode;

  SettingsProvider({required CacheService cacheService})
    : _cacheService = cacheService {
    _username = _cacheService.getUsername();
    _isDarkMode = _cacheService.getThemeMode();
  }

  // ─── Getters ──────────────────────────────────────────────────

  String get username => _username;
  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  String get lastRefreshSource => _cacheService.getLastRefreshSource();

  DateTime? get lastRefreshTime => _cacheService.getLastRefreshTime();

  String get lastRefreshTimeFormatted {
    final time = lastRefreshTime;
    if (time == null) return 'Never';
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  // ─── Actions ──────────────────────────────────────────────────

  Future<void> setUsername(String name) async {
    _username = name.trim().isEmpty ? 'User' : name.trim();
    await _cacheService.saveUsername(_username);
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await _cacheService.saveThemeMode(_isDarkMode);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    await _cacheService.saveThemeMode(_isDarkMode);
    notifyListeners();
  }

  // Expose cached devices count for UI
  int get cachedCount => _cacheService.getCachedDevices().length;

  // Expose login status
  bool get isLoggedIn => _cacheService.getLoginStatus();

  /// Clear local login status and reset basic user state
  Future<void> logout() async {
    await _cacheService.saveLoginStatus(false);
    _username = AppStrings.defaultUsername;
    notifyListeners();
  }

  Future<void> clearCache() async {
    await _cacheService.clearCache();
    notifyListeners();
  }

  Future<void> clearAll() async {
    await _cacheService.clearAll();
    _username = 'User';
    _isDarkMode = false;
    notifyListeners();
  }
}
