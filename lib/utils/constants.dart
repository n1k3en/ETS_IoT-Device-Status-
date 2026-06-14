class ApiConstants {
  static const String baseUrl = 'https://dummyjson.com';
  static const String productsEndpoint = '$baseUrl/products';
  static const int timeoutSeconds = 10;
}

class CacheKeys {
  static const String cachedDevices = 'cached_devices';
  static const String username = 'username';
  static const String isDarkMode = 'is_dark_mode';
  static const String lastRefreshTime = 'last_refresh_time';
  static const String lastRefreshSource = 'last_refresh_source';
  static const String isLoggedIn = 'is_logged_in';
}

class AppStrings {
  static const String appName = 'IoT Dashboard';
  static const String appVersion = '1.0.0';
  static const String onlineData = 'Online Data';
  static const String cachedData = 'Cached Data';
  static const String noData = 'No Data';
  static const String defaultUsername = 'User';
}
