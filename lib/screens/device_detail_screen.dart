import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/device_provider.dart';
import '../providers/settings_provider.dart';
import '../models/iot_device.dart';
import '../utils/app_theme.dart';

class DeviceDetailScreen extends StatelessWidget {
  final int deviceId;

  const DeviceDetailScreen({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context) {
    final deviceProvider = context.watch<DeviceProvider>();
    final isDark = context.watch<SettingsProvider>().isDarkMode;
    final device = deviceProvider.getDeviceById(deviceId);

    if (device == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Device Detail')),
        body: const Center(child: Text('Device not found')),
      );
    }

    final statusColor = device.isOnline ? AppColors.online : AppColors.offline;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ─── Hero App Bar ────────────────────────────────────
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: isDark ? AppColors.primaryMid : Colors.white,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Background gradient
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: device.isOnline
                            ? [const Color(0xFF00897B), const Color(0xFF004D40)]
                            : [const Color(0xFF616161), const Color(0xFF424242)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  // Device image thumbnail
                  if (device.imageUrl.isNotEmpty)
                    Positioned(
                      right: -20,
                      bottom: -10,
                      child: Opacity(
                        opacity: 0.2,
                        child: Image.network(
                          device.imageUrl,
                          width: 200,
                          height: 200,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  // Content over gradient
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Status badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: statusColor.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: statusColor,
                                  boxShadow: [
                                    BoxShadow(
                                      color: statusColor.withValues(alpha: 0.6),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                device.statusText,
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          device.deviceName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          device.deviceType,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─── Body Content ─────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Sensor Readings ──────────────────────────
                  Text(
                    'Sensor Readings',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildGaugeCard(
                          context,
                          'Temperature',
                          '${device.temperature.toStringAsFixed(1)}°C',
                          device.temperature / 65,
                          Icons.thermostat,
                          _getTemperatureColor(device.temperature),
                          isDark,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildGaugeCard(
                          context,
                          'Humidity',
                          '${device.humidity.toStringAsFixed(1)}%',
                          device.humidity / 100,
                          Icons.water_drop,
                          AppColors.info,
                          isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildGaugeCard(
                          context,
                          'Battery',
                          '${device.batteryLevel}%',
                          device.batteryLevel / 100,
                          Icons.battery_std,
                          _getBatteryColor(device.batteryLevel),
                          isDark,
                          subtitle: device.batteryStatus,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildGaugeCard(
                          context,
                          'Signal',
                          '${device.signalStrength.round()}%',
                          device.signalStrength / 100,
                          Icons.signal_cellular_alt,
                          _getSignalColor(device.signalStrength),
                          isDark,
                          subtitle: device.signalStatus,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ── Device Information ───────────────────────
                  Text(
                    'Device Information',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoCard(context, device, isDark),

                  const SizedBox(height: 24),

                  // ── Description ──────────────────────────────
                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cardDark : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark
                            ? AppColors.divider.withValues(alpha: 0.3)
                            : AppColors.dividerLight,
                      ),
                    ),
                    child: Text(
                      device.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            height: 1.6,
                          ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Gauge Card ─────────────────────────────────────────────

  Widget _buildGaugeCard(
    BuildContext context,
    String label,
    String value,
    double progress,
    IconData icon,
    Color color,
    bool isDark, {
    String? subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? AppColors.divider.withValues(alpha: 0.3)
              : AppColors.dividerLight,
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.textSecondary : AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textPrimary : AppColors.textDark,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              backgroundColor: color.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Info Card ──────────────────────────────────────────────

  Widget _buildInfoCard(
      BuildContext context, IoTDevice device, bool isDark) {
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm');
    
    final items = [
      _InfoItem(Icons.tag, 'Device ID', '#${device.id}'),
      _InfoItem(Icons.category_outlined, 'Type', device.deviceType),
      _InfoItem(Icons.location_on_outlined, 'Location', device.location),
      _InfoItem(
          Icons.access_time, 'Last Seen', dateFormat.format(device.lastSeen)),
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? AppColors.divider.withValues(alpha: 0.3)
              : AppColors.dividerLight,
        ),
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Icon(item.icon,
                        size: 18,
                        color: isDark
                            ? AppColors.textSecondary
                            : AppColors.textMuted),
                    const SizedBox(width: 12),
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? AppColors.textSecondary
                            : AppColors.textMuted,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      item.value,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.textPrimary
                            : AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
              if (index < items.length - 1)
                Divider(
                  height: 1,
                  color: isDark ? AppColors.divider : AppColors.dividerLight,
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Color _getTemperatureColor(double temp) {
    if (temp > 45) return AppColors.accent;
    if (temp > 30) return AppColors.warning;
    return AppColors.info;
  }

  Color _getBatteryColor(int level) {
    if (level > 60) return AppColors.online;
    if (level > 30) return AppColors.warning;
    return AppColors.accent;
  }

  Color _getSignalColor(double strength) {
    if (strength > 60) return AppColors.online;
    if (strength > 30) return AppColors.warning;
    return AppColors.accent;
  }
}

class _InfoItem {
  final IconData icon;
  final String label;
  final String value;

  _InfoItem(this.icon, this.label, this.value);
}
