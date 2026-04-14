import 'dart:convert';
import 'dart:math';

class IoTDevice {
  final int id;
  final String deviceName;
  final String description;
  final String deviceType;
  final double temperature;
  final double humidity;
  final int batteryLevel;
  final double signalStrength;
  final bool isOnline;
  final String location;
  final String imageUrl;
  final DateTime lastSeen;

  IoTDevice({
    required this.id,
    required this.deviceName,
    required this.description,
    required this.deviceType,
    required this.temperature,
    required this.humidity,
    required this.batteryLevel,
    required this.signalStrength,
    required this.isOnline,
    required this.location,
    required this.imageUrl,
    required this.lastSeen,
  });

  // ─── Predefined IoT Sensor Data ─────────────────────────────

  /// Realistic IoT sensor device names
  static const List<String> _sensorNames = [
    'DHT22 Temp & Humidity',
    'MQ-135 Air Quality',
    'PIR HC-SR501 Motion',
    'BMP280 Barometer',
    'DS18B20 Waterproof Temp',
    'TSL2561 Light Sensor',
    'MQ-2 Gas & Smoke',
    'HC-SR04 Ultrasonic',
    'ADXL345 Accelerometer',
    'MAX30102 Heart Rate',
    'SHT31 Precision Humidity',
    'SGP30 VOC & eCO2',
    'VL53L0X LiDAR Range',
    'INA219 Power Monitor',
    'MPU6050 Gyroscope',
    'BME680 Environment',
    'CCS811 CO2 Sensor',
    'VEML7700 Ambient Light',
    'MLX90614 IR Thermometer',
    'PMSA003 Particulate',
    'SCD30 CO2 Module',
    'AS7341 Spectral Sensor',
    'LPS22HB Pressure',
    'SHTC3 Temp & Humidity',
    'TCS34725 Color Sensor',
    'SI7021 Climate Sensor',
    'AHT20 Digital Temp',
    'MCP9808 High-Acc Temp',
    'LSM6DSO IMU Sensor',
    'APDS9960 Gesture Sensor',
  ];

  /// Realistic IoT device types
  static const List<String> _deviceTypes = [
    'Temperature Sensor',
    'Air Quality Sensor',
    'Motion Detector',
    'Pressure Sensor',
    'Waterproof Temp Probe',
    'Light Sensor',
    'Gas Detector',
    'Distance Sensor',
    'Vibration Sensor',
    'Health Monitor',
    'Humidity Sensor',
    'VOC Sensor',
    'LiDAR Sensor',
    'Power Monitor',
    'Gyroscope Module',
    'Environmental Sensor',
    'CO2 Sensor',
    'Ambient Light Sensor',
    'IR Thermometer',
    'Particulate Sensor',
    'CO2 Module',
    'Spectral Sensor',
    'Barometric Sensor',
    'Climate Sensor',
    'Color Sensor',
    'Climate Monitor',
    'Digital Thermometer',
    'Precision Thermometer',
    'IMU Sensor',
    'Gesture Sensor',
  ];

  /// Realistic IoT deployment locations
  static const List<String> _locations = [
    'Server Room A',
    'Greenhouse B2',
    'Warehouse Zone 3',
    'Office Floor 2',
    'Rooftop Station',
    'Basement Level 1',
    'Lab Room 101',
    'Factory Line 4',
    'Cold Storage Unit',
    'Parking Lot B',
    'Garden Sector 7',
    'HVAC Duct Main',
    'Assembly Hall C',
    'Data Center Rack 5',
    'Reception Lobby',
    'Kitchen Area',
    'Swimming Pool',
    'Security Gate 1',
    'Loading Dock 2',
    'Control Room',
    'Boiler Room',
    'Clean Room ISO-7',
    'Workshop E',
    'Meeting Room 3A',
    'Elevator Shaft 2',
    'Storage Room 4B',
    'Outdoor Station N',
    'Corridor Wing C',
    'Server Room B',
    'Electrical Panel 6',
  ];

  /// Realistic sensor descriptions
  static const List<String> _descriptions = [
    'High-precision digital temperature and humidity sensor with calibrated output. Measures ambient conditions in real-time with ±0.5°C accuracy.',
    'Sensitive air quality sensor detecting NH3, NOx, alcohol, benzene, smoke, and CO2. Ideal for indoor air quality monitoring systems.',
    'Passive infrared motion detector with adjustable sensitivity and delay. Detects human movement within 7-meter range at 120° angle.',
    'Barometric pressure sensor with temperature compensation. Provides altitude estimation and weather prediction data via I2C interface.',
    'Waterproof stainless steel temperature probe with 1-Wire protocol. Suitable for liquid, soil, and harsh environment monitoring.',
    'Digital luminosity sensor with wide dynamic range (0.1 to 40,000 lux). Approximates human eye response for accurate light measurement.',
    'Combustible gas and smoke sensor for detecting LPG, methane, propane, hydrogen, and smoke. Provides both digital and analog output.',
    'Ultrasonic distance measuring sensor with 2cm-400cm range. Non-contact measurement ideal for liquid level and object detection.',
    '3-axis digital accelerometer with high resolution (13-bit). Detects vibration, tilt, and motion for structural health monitoring.',
    'Integrated pulse oximetry and heart-rate sensor module. Measures SpO2 and heart rate via reflective photoplethysmography.',
    'High-accuracy humidity and temperature sensor with ±2% RH tolerance. Features alert mode and configurable measurement resolution.',
    'Multi-pixel gas sensor for indoor air quality. Measures TVOC and eCO2 with on-chip baseline compensation.',
    'Time-of-Flight laser-ranging sensor with 2m range. Provides precise distance measurement independent of target reflectance.',
    'Bidirectional current and power monitor with I2C interface. Measures voltage, current, and power consumption of connected devices.',
    '6-axis motion tracking device combining 3-axis gyroscope and 3-axis accelerometer. Features Digital Motion Processor for complex calculations.',
    'Low-power gas sensor for air quality monitoring. Measures temperature, humidity, barometric pressure, and VOC gas levels.',
    'Ultra-low power digital gas sensor for CO2 and TVOC monitoring. Ideal for indoor air quality devices with metal oxide sensing.',
    'High accuracy ambient light sensor with I2C interface. Features programmable gain and integration time settings.',
    'Non-contact infrared thermometer with 0.5°C accuracy. Measures both ambient and object temperature simultaneously.',
    'Laser-based particulate matter concentration sensor. Detects PM1.0, PM2.5, and PM10 particles for air pollution monitoring.',
    'High-accuracy CO2 sensor module with humidity and temperature output. Uses NDIR technology for reliable CO2 measurement.',
    'Multi-channel spectral sensor with 11 wavelengths (350-1000nm). Enables advanced spectral analysis applications.',
    'Ultra-compact absolute barometric pressure sensor. Features 24-bit pressure data with 0.0002 hPa resolution.',
    'Digital humidity and temperature sensor with ultra-low power consumption. Fast startup time of less than 1 millisecond.',
    'RGB color sensor with IR blocking filter and integrated UV/IR channels. Provides color temperature and lux measurement.',
    'Digital relative humidity and temperature sensor with I2C interface. Factory-calibrated with ±3% RH accuracy.',
    'Digital temperature and humidity sensor with I2C output. Features ±0.3°C temperature accuracy for precise climate monitoring.',
    'High-accuracy temperature sensor with ±0.25°C tolerance. Programmable resolution from 0.0625°C to 0.5°C.',
    'High-performance 6-axis IMU with machine learning core. Embeds advanced motion detection for activity recognition.',
    'Digital proximity, ambient light, RGB color, and gesture sensor. Provides gesture detection for contactless control.',
  ];

  /// Icons for IoT devices (using Flutter icon URLs from a placeholder)
  static const String _defaultImageBase = 'https://cdn-icons-png.flaticon.com/128';
  static const List<String> _iconUrls = [
    '$_defaultImageBase/3208/3208726.png',   // thermometer
    '$_defaultImageBase/2933/2933006.png',   // air quality
    '$_defaultImageBase/3208/3208752.png',   // motion
    '$_defaultImageBase/3208/3208747.png',   // pressure
    '$_defaultImageBase/3208/3208726.png',   // temperature
    '$_defaultImageBase/702/702814.png',     // light bulb
    '$_defaultImageBase/3208/3208736.png',   // gas
    '$_defaultImageBase/3208/3208683.png',   // distance
    '$_defaultImageBase/3208/3208688.png',   // vibration
    '$_defaultImageBase/2382/2382461.png',   // heart
    '$_defaultImageBase/4148/4148438.png',   // humidity
    '$_defaultImageBase/2933/2933006.png',   // VOC
    '$_defaultImageBase/3208/3208683.png',   // lidar
    '$_defaultImageBase/2592/2592317.png',   // power
    '$_defaultImageBase/3208/3208688.png',   // gyroscope
    '$_defaultImageBase/2933/2933006.png',   // environment
    '$_defaultImageBase/2933/2933006.png',   // CO2
    '$_defaultImageBase/702/702814.png',     // ambient light
    '$_defaultImageBase/3208/3208726.png',   // IR thermo
    '$_defaultImageBase/2933/2933006.png',   // particulate
    '$_defaultImageBase/2933/2933006.png',   // CO2 module
    '$_defaultImageBase/702/702814.png',     // spectral
    '$_defaultImageBase/3208/3208747.png',   // barometric
    '$_defaultImageBase/4148/4148438.png',   // climate
    '$_defaultImageBase/702/702814.png',     // color
    '$_defaultImageBase/4148/4148438.png',   // climate monitor
    '$_defaultImageBase/3208/3208726.png',   // digital thermo
    '$_defaultImageBase/3208/3208726.png',   // precision thermo
    '$_defaultImageBase/3208/3208688.png',   // IMU
    '$_defaultImageBase/3208/3208752.png',   // gesture
  ];

  // ─── Factory Constructors ───────────────────────────────────

  /// Transform DummyJSON product data into IoT Device
  /// Uses the product's numeric ID to deterministically pick
  /// realistic IoT sensor names, types, locations, and descriptions
  factory IoTDevice.fromProductJson(Map<String, dynamic> json) {
    final id = json['id'] as int;
    final random = Random(id);
    final price = (json['price'] as num).toDouble();
    final rating = (json['rating'] as num?)?.toDouble() ?? 3.5;
    final stock = (json['stock'] as num?)?.toInt() ?? 50;

    // Use ID to index into predefined IoT data (wrap around)
    final idx = (id - 1) % _sensorNames.length;

    // Generate a realistic last seen time within the last 24 hours
    final hoursAgo = random.nextInt(24);
    final minutesAgo = random.nextInt(60);

    // Generate realistic sensor readings from product numeric fields
    final temperature = (price % 35) + 18; // Range: 18-53°C
    final humidity = ((price * 1.7) % 50) + 30; // Range: 30-80%
    final battery = ((stock * 3 + id * 7) % 91) + 10; // Range: 10-100%
    final signal = (rating * 20).clamp(0.0, 100.0);
    final isOnline = stock > 10;

    return IoTDevice(
      id: id,
      deviceName: _sensorNames[idx],
      description: _descriptions[idx],
      deviceType: _deviceTypes[idx],
      temperature: double.parse(temperature.toStringAsFixed(1)),
      humidity: double.parse(humidity.toStringAsFixed(1)),
      batteryLevel: battery.clamp(5, 100),
      signalStrength: signal,
      isOnline: isOnline,
      location: _locations[idx],
      imageUrl: _iconUrls[idx],
      lastSeen: DateTime.now().subtract(
        Duration(hours: hoursAgo, minutes: minutesAgo),
      ),
    );
  }

  /// Create from cache JSON
  factory IoTDevice.fromCacheJson(Map<String, dynamic> json) {
    return IoTDevice(
      id: json['id'] as int,
      deviceName: json['deviceName'] as String,
      description: json['description'] as String,
      deviceType: json['deviceType'] as String,
      temperature: (json['temperature'] as num).toDouble(),
      humidity: (json['humidity'] as num).toDouble(),
      batteryLevel: json['batteryLevel'] as int,
      signalStrength: (json['signalStrength'] as num).toDouble(),
      isOnline: json['isOnline'] as bool,
      location: json['location'] as String,
      imageUrl: json['imageUrl'] as String,
      lastSeen: DateTime.parse(json['lastSeen'] as String),
    );
  }

  // ─── Serialization ─────────────────────────────────────────

  /// Serialize to JSON for caching
  Map<String, dynamic> toCacheJson() {
    return {
      'id': id,
      'deviceName': deviceName,
      'description': description,
      'deviceType': deviceType,
      'temperature': temperature,
      'humidity': humidity,
      'batteryLevel': batteryLevel,
      'signalStrength': signalStrength,
      'isOnline': isOnline,
      'location': location,
      'imageUrl': imageUrl,
      'lastSeen': lastSeen.toIso8601String(),
    };
  }

  static String toJsonList(List<IoTDevice> devices) {
    return jsonEncode(devices.map((d) => d.toCacheJson()).toList());
  }

  static List<IoTDevice> fromJsonList(String jsonString) {
    final List<dynamic> list = jsonDecode(jsonString);
    return list.map((json) => IoTDevice.fromCacheJson(json)).toList();
  }

  // ─── Computed Properties ────────────────────────────────────

  /// Get status text
  String get statusText => isOnline ? 'Online' : 'Offline';

  /// Get battery status description
  String get batteryStatus {
    if (batteryLevel > 75) return 'Excellent';
    if (batteryLevel > 50) return 'Good';
    if (batteryLevel > 25) return 'Low';
    return 'Critical';
  }

  /// Get signal status description
  String get signalStatus {
    if (signalStrength > 75) return 'Excellent';
    if (signalStrength > 50) return 'Good';
    if (signalStrength > 25) return 'Weak';
    return 'Poor';
  }
}
