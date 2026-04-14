import 'package:flutter/material.dart';
import '../models/iot_device.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';
import '../utils/constants.dart';

enum DataState { initial, loading, loaded, error, empty }
enum DataSource { online, cached, none }

class DeviceProvider extends ChangeNotifier {
  final ApiService _apiService;
  final CacheService _cacheService;

  List<IoTDevice> _devices = [];
  DataState _state = DataState.initial;
  DataSource _dataSource = DataSource.none;
  String _errorMessage = '';
  String _searchQuery = '';

  DeviceProvider({
    required ApiService apiService,
    required CacheService cacheService,
  })  : _apiService = apiService,
        _cacheService = cacheService;

  // ─── Getters ──────────────────────────────────────────────────

  List<IoTDevice> get devices {
    if (_searchQuery.isEmpty) return _devices;
    return _devices
        .where((d) =>
            d.deviceName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            d.deviceType.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            d.location.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  List<IoTDevice> get allDevices => _devices;
  DataState get state => _state;
  DataSource get dataSource => _dataSource;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  int get onlineCount => _devices.where((d) => d.isOnline).length;
  int get offlineCount => _devices.where((d) => !d.isOnline).length;
  int get totalDevices => _devices.length;

  double get avgBattery {
    if (_devices.isEmpty) return 0;
    return _devices.map((d) => d.batteryLevel).reduce((a, b) => a + b) / _devices.length;
  }

  double get avgSignal {
    if (_devices.isEmpty) return 0;
    return _devices.map((d) => d.signalStrength).reduce((a, b) => a + b) / _devices.length;
  }

  String get dataSourceLabel {
    switch (_dataSource) {
      case DataSource.online:
        return AppStrings.onlineData;
      case DataSource.cached:
        return AppStrings.cachedData;
      case DataSource.none:
        return AppStrings.noData;
    }
  }

  // ─── Actions ──────────────────────────────────────────────────

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Fetch devices — try API first, fallback to cache
  Future<void> fetchDevices() async {
    _state = DataState.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      // Try fetching from API
      final apiDevices = await _apiService.fetchDevices();
      _devices = apiDevices;
      _dataSource = DataSource.online;
      _state = apiDevices.isEmpty ? DataState.empty : DataState.loaded;

      // Cache the data
      await _cacheService.cacheDevices(apiDevices);
      await _cacheService.saveLastRefreshSource(AppStrings.onlineData);
    } catch (e) {
      // Fallback to cache
      final cachedDevices = _cacheService.getCachedDevices();
      if (cachedDevices.isNotEmpty) {
        _devices = cachedDevices;
        _dataSource = DataSource.cached;
        _state = DataState.loaded;
        await _cacheService.saveLastRefreshSource(AppStrings.cachedData);
      } else {
        _devices = [];
        _dataSource = DataSource.none;
        _state = DataState.error;
        _errorMessage = e is ApiException
            ? e.message
            : 'Failed to load devices. No cached data available.';
      }
    }

    notifyListeners();
  }

  /// Force refresh from API
  Future<void> refreshDevices() async {
    await fetchDevices();
  }

  /// Get a device by ID from the loaded list
  IoTDevice? getDeviceById(int id) {
    try {
      return _devices.firstWhere((d) => d.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
