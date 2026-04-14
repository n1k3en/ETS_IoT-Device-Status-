import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../providers/device_provider.dart';
import '../providers/settings_provider.dart';
import '../models/iot_device.dart';
import '../utils/app_theme.dart';
import 'device_detail_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deviceProvider = context.watch<DeviceProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final isDark = settingsProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${settingsProvider.username} 👋',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Text('IoT Dashboard'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => deviceProvider.refreshDevices(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Data Source Banner
            SliverToBoxAdapter(
              child: _buildDataSourceBanner(deviceProvider, isDark),
            ),

            // Stats Cards
            if (deviceProvider.state == DataState.loaded)
              SliverToBoxAdapter(
                child: _buildStatsRow(deviceProvider, isDark),
              ),

            // Search Bar
            if (deviceProvider.state == DataState.loaded)
              SliverToBoxAdapter(
                child: _buildSearchBar(deviceProvider, isDark),
              ),

            // Content: Loading / Error / Empty / Device List
            _buildContent(deviceProvider, isDark),
          ],
        ),
      ),
    );
  }

  // ─── Data Source Banner ───────────────────────────────────────

  Widget _buildDataSourceBanner(DeviceProvider provider, bool isDark) {
    if (provider.dataSource == DataSource.none) return const SizedBox.shrink();

    final isOnline = provider.dataSource == DataSource.online;
    final color = isOnline ? AppColors.online : AppColors.cached;
    final icon = isOnline ? Icons.cloud_done_outlined : Icons.cached;
    final label = provider.dataSourceLabel;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.15 : 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const Spacer(),
          Text(
            context.read<SettingsProvider>().lastRefreshTimeFormatted,
            style: TextStyle(
              color: color.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Stats Row ────────────────────────────────────────────────

  Widget _buildStatsRow(DeviceProvider provider, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          _buildStatCard(
            'Total',
            provider.totalDevices.toString(),
            Icons.devices_other,
            AppColors.info,
            isDark,
          ),
          const SizedBox(width: 8),
          _buildStatCard(
            'Online',
            provider.onlineCount.toString(),
            Icons.wifi,
            AppColors.online,
            isDark,
          ),
          const SizedBox(width: 8),
          _buildStatCard(
            'Battery',
            '${provider.avgBattery.round()}%',
            Icons.battery_std,
            AppColors.warning,
            isDark,
          ),
          const SizedBox(width: 8),
          _buildStatCard(
            'Signal',
            '${provider.avgSignal.round()}%',
            Icons.signal_cellular_alt,
            AppColors.primary,
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: color.withValues(alpha: 0.2),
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
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: isDark ? AppColors.textPrimary : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? AppColors.textSecondary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Search Bar ───────────────────────────────────────────────

  Widget _buildSearchBar(DeviceProvider provider, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => provider.setSearchQuery(value),
        decoration: InputDecoration(
          hintText: 'Search devices...',
          prefixIcon: Icon(
            Icons.search,
            color: isDark ? AppColors.textSecondary : AppColors.textMuted,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    provider.setSearchQuery('');
                  },
                )
              : null,
        ),
      ),
    );
  }

  // ─── Content ──────────────────────────────────────────────────

  Widget _buildContent(DeviceProvider provider, bool isDark) {
    switch (provider.state) {
      case DataState.initial:
      case DataState.loading:
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _buildShimmerCard(isDark),
            childCount: 6,
          ),
        );

      case DataState.error:
        return SliverFillRemaining(
          child: _buildErrorState(provider, isDark),
        );

      case DataState.empty:
        return SliverFillRemaining(
          child: _buildEmptyState(isDark),
        );

      case DataState.loaded:
        final devices = provider.devices;
        if (devices.isEmpty) {
          return SliverFillRemaining(
            child: _buildEmptyState(isDark, isSearchEmpty: true),
          );
        }
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              if (index == devices.length) {
                return const SizedBox(height: 20);
              }
              return _buildDeviceCard(devices[index], isDark);
            },
            childCount: devices.length + 1,
          ),
        );
    }
  }

  // ─── Shimmer Loading Card ─────────────────────────────────────

  Widget _buildShimmerCard(bool isDark) {
    return Shimmer.fromColors(
      baseColor: isDark ? AppColors.cardDark : Colors.grey.shade200,
      highlightColor:
          isDark ? AppColors.surface : Colors.grey.shade100,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        height: 100,
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  // ─── Error State ──────────────────────────────────────────────

  Widget _buildErrorState(DeviceProvider provider, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent.withValues(alpha: 0.1),
              ),
              child: const Icon(
                Icons.cloud_off,
                size: 40,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Connection Error',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => provider.refreshDevices(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Empty State ──────────────────────────────────────────────

  Widget _buildEmptyState(bool isDark, {bool isSearchEmpty = false}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.info.withValues(alpha: 0.1),
              ),
              child: Icon(
                isSearchEmpty ? Icons.search_off : Icons.sensors_off,
                size: 40,
                color: AppColors.info,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isSearchEmpty ? 'No Results Found' : 'No Devices',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              isSearchEmpty
                  ? 'Try adjusting your search query'
                  : 'No IoT devices are registered yet',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  // ─── Device Card ──────────────────────────────────────────────

  Widget _buildDeviceCard(IoTDevice device, bool isDark) {
    final statusColor = device.isOnline ? AppColors.online : AppColors.offline;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DeviceDetailScreen(deviceId: device.id),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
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
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            // Device Image / Icon
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: statusColor.withValues(alpha: 0.1),
              ),
              child: device.imageUrl.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        device.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.sensors,
                          color: statusColor,
                          size: 28,
                        ),
                      ),
                    )
                  : Icon(
                      Icons.sensors,
                      color: statusColor,
                      size: 28,
                    ),
            ),
            const SizedBox(width: 14),

            // Device Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          device.deviceName,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: isDark
                                ? AppColors.textPrimary
                                : AppColors.textDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _buildStatusBadge(device, isDark),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    device.deviceType,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.textSecondary
                          : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildMetricChip(
                        Icons.battery_std,
                        '${device.batteryLevel}%',
                        _getBatteryColor(device.batteryLevel),
                        isDark,
                      ),
                      const SizedBox(width: 10),
                      _buildMetricChip(
                        Icons.signal_cellular_alt,
                        '${device.signalStrength.round()}%',
                        _getSignalColor(device.signalStrength),
                        isDark,
                      ),
                      const Spacer(),
                      Icon(
                        Icons.access_time,
                        size: 12,
                        color: isDark
                            ? AppColors.textSecondary
                            : AppColors.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatLastSeen(device.lastSeen),
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? AppColors.textSecondary
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              color: isDark ? AppColors.textSecondary : AppColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(IoTDevice device, bool isDark) {
    final color = device.isOnline ? AppColors.online : AppColors.offline;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            device.statusText,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricChip(
      IconData icon, String value, Color color, bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isDark ? AppColors.textPrimary : AppColors.textDark,
          ),
        ),
      ],
    );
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

  String _formatLastSeen(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
