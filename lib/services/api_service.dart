import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/iot_device.dart';
import '../utils/constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException: $message (status: $statusCode)';
}

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Fetch all IoT devices from DummyJSON products API
  Future<List<IoTDevice>> fetchDevices() async {
    try {
      final uri = Uri.parse('${ApiConstants.productsEndpoint}?limit=30');
      final response = await _client.get(uri).timeout(
        const Duration(seconds: ApiConstants.timeoutSeconds),
        onTimeout: () {
          throw ApiException('Connection timed out. Please check your internet.');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final products = data['products'] as List<dynamic>;
        return products
            .map((json) => IoTDevice.fromProductJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ApiException(
          'Failed to load devices',
          statusCode: response.statusCode,
        );
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Network error: ${e.toString()}');
    }
  }

  /// Fetch a single device by ID
  Future<IoTDevice> fetchDeviceById(int id) async {
    try {
      final uri = Uri.parse('${ApiConstants.productsEndpoint}/$id');
      final response = await _client.get(uri).timeout(
        const Duration(seconds: ApiConstants.timeoutSeconds),
        onTimeout: () {
          throw ApiException('Connection timed out.');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return IoTDevice.fromProductJson(data as Map<String, dynamic>);
      } else {
        throw ApiException(
          'Device not found',
          statusCode: response.statusCode,
        );
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Network error: ${e.toString()}');
    }
  }

  void dispose() {
    _client.close();
  }
}
