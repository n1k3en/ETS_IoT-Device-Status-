import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/device_provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final deviceProvider = context.watch<DeviceProvider>();
    final isDark = settingsProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ─── Profile Section ──────────────────────────────────
          _buildSectionTitle(context, 'Profile'),
          const SizedBox(height: 8),
          _buildProfileCard(context, settingsProvider, isDark),

          const SizedBox(height: 24),

          // ─── Preferences ─────────────────────────────────────
          _buildSectionTitle(context, 'Preferences'),
          const SizedBox(height: 8),
          _buildPreferencesCard(context, settingsProvider, isDark),

          const SizedBox(height: 24),

          // ─── Data Management ─────────────────────────────────
          _buildSectionTitle(context, 'Data Management'),
          const SizedBox(height: 8),
          _buildDataCard(context, settingsProvider, deviceProvider, isDark),

          const SizedBox(height: 24),

          // ─── About ───────────────────────────────────────────
          _buildSectionTitle(context, 'About'),
          const SizedBox(height: 8),
          _buildAboutCard(context, settingsProvider, isDark),

          const SizedBox(height: 16),

          // Logout Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: ElevatedButton.icon(
              onPressed: () async {
                await settingsProvider.logout();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Logged out (local status cleared)'),
                    backgroundColor: AppColors.primary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.logout_outlined),
              label: const Text('Logout'),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }

  // ─── Profile Card ───────────────────────────────────────────

  Widget _buildProfileCard(
      BuildContext context, SettingsProvider provider, bool isDark) {
    return Container(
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
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              provider.username.isNotEmpty
                  ? provider.username[0].toUpperCase()
                  : 'U',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
          ),
        ),
        title: Text(
          provider.username,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textPrimary : AppColors.textDark,
          ),
        ),
        subtitle: Text(
          'Tap to edit username',
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppColors.textSecondary : AppColors.textMuted,
          ),
        ),
        trailing: Icon(
          Icons.edit_outlined,
          color: AppColors.primary,
          size: 20,
        ),
        onTap: () => _showUsernameDialog(context, provider),
      ),
    );
  }

  void _showUsernameDialog(BuildContext context, SettingsProvider provider) {
    final controller = TextEditingController(text: provider.username);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Username'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter your name',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.setUsername(controller.text);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // ─── Preferences Card ──────────────────────────────────────

  Widget _buildPreferencesCard(
      BuildContext context, SettingsProvider provider, bool isDark) {
    return Container(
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
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: SwitchListTile(
        title: Text(
          'Dark Mode',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: isDark ? AppColors.textPrimary : AppColors.textDark,
          ),
        ),
        subtitle: Text(
          provider.isDarkMode ? 'Dark theme active' : 'Light theme active',
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppColors.textSecondary : AppColors.textMuted,
          ),
        ),
        secondary: Icon(
          provider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
          color: AppColors.primary,
        ),
        value: provider.isDarkMode,
        activeTrackColor: AppColors.primary.withValues(alpha: 0.5),
        onChanged: (_) => provider.toggleTheme(),
      ),
    );
  }

  // ─── Data Card ─────────────────────────────────────────────

    Widget _buildDataCard(BuildContext context, SettingsProvider provider,
      DeviceProvider deviceProvider, bool isDark) {
    return Container(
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
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.refresh,
              color: AppColors.info,
            ),
            title: Text(
              'Last Refresh',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.textPrimary : AppColors.textDark,
              ),
            ),
            subtitle: Text(
              '${provider.lastRefreshSource} • ${provider.lastRefreshTimeFormatted}',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.textSecondary : AppColors.textMuted,
              ),
            ),
          ),
          Divider(
            height: 1,
            color: isDark ? AppColors.divider : AppColors.dividerLight,
          ),
          // Labels for Online / Cached data
          ListTile(
            leading: Icon(
              Icons.cloud,
              color: AppColors.primary,
            ),
            title: Text(
              AppStrings.onlineData,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.textPrimary : AppColors.textDark,
              ),
            ),
            subtitle: Text(
              '${deviceProvider.onlineCount} devices online',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.textSecondary : AppColors.textMuted,
              ),
            ),
          ),
          Divider(
            height: 1,
            color: isDark ? AppColors.divider : AppColors.dividerLight,
          ),
          ListTile(
            leading: Icon(
              Icons.storage,
              color: AppColors.accent,
            ),
            title: Text(
              AppStrings.cachedData,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.textPrimary : AppColors.textDark,
              ),
            ),
            subtitle: Text(
              '${provider.cachedCount} cached devices',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.textSecondary : AppColors.textMuted,
              ),
            ),
          ),
          Divider(
            height: 1,
            color: isDark ? AppColors.divider : AppColors.dividerLight,
          ),
          ListTile(
            leading: Icon(
              Icons.delete_outline,
              color: AppColors.accent,
            ),
            title: Text(
              'Clear Cache',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.textPrimary : AppColors.textDark,
              ),
            ),
            subtitle: Text(
              'Remove cached device data',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.textSecondary : AppColors.textMuted,
              ),
            ),
            onTap: () => _showClearCacheDialog(context, provider),
          ),
        ],
      ),
    );
  }

  void _showClearCacheDialog(BuildContext context, SettingsProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text(
          'This will remove all cached device data. The app will need to fetch data from the API on next refresh.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.clearCache();
              // Also trigger a refetch
              context.read<DeviceProvider>().fetchDevices();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Cache cleared successfully'),
                  backgroundColor: AppColors.primary,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  // ─── About Card ────────────────────────────────────────────

  Widget _buildAboutCard(
      BuildContext context, SettingsProvider provider, bool isDark) {
    return Container(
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
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        children: [
          _buildAboutItem(
            Icons.info_outline,
            'Version',
            AppStrings.appVersion,
            isDark,
          ),
          Divider(
            height: 1,
            color: isDark ? AppColors.divider : AppColors.dividerLight,
          ),
          _buildAboutItem(
            Icons.api,
            'Data Source',
            'DummyJSON API',
            isDark,
          ),
          Divider(
            height: 1,
            color: isDark ? AppColors.divider : AppColors.dividerLight,
          ),
          _buildAboutItem(
            Icons.storage,
            'Local Storage',
            'SharedPreferences',
            isDark,
          ),
          Divider(
            height: 1,
            color: isDark ? AppColors.divider : AppColors.dividerLight,
          ),
          _buildAboutItem(
            Icons.account_tree_outlined,
            'State Management',
            'Provider',
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildAboutItem(
      IconData icon, String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon,
              size: 20,
              color: isDark ? AppColors.textSecondary : AppColors.textMuted),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppColors.textSecondary : AppColors.textMuted,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.textPrimary : AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
