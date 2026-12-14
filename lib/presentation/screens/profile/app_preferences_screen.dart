import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/config/constants.dart';
import 'package:sparrow/core/services/app_preferences_service.dart';

/// Settings → Preferences screen.
///
/// Covers theme mode, data usage, content preferences, language,
/// accessibility, and push notification permission. All values are
/// persisted via [AppPreferencesService] (Hive) so they survive restarts.
class AppPreferencesScreen extends StatefulWidget {
  const AppPreferencesScreen({super.key});

  @override
  State<AppPreferencesScreen> createState() => _AppPreferencesScreenState();
}

class _AppPreferencesScreenState extends State<AppPreferencesScreen> {
  final AppPreferencesService _prefs = AppPreferencesService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SparrowColors.background,
      appBar: AppBar(
        title: const Text('Preferences', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Appearance
          _buildSectionHeader('Appearance'),
          _PreferenceTile(
            iconAsset: 'assets/icons/dark_mode.svg',
            title: 'Theme',
            subtitle: _prefs.themeModeLabel,
            onTap: () => _showThemeDialog(context),
          ),

          const SizedBox(height: 24),

          // Data usage
          _buildSectionHeader('Data Usage'),
          _PreferenceTile(
            iconAsset: 'assets/icons/settings.svg',
            title: 'Data Usage',
            subtitle: _prefs.dataUsageLabel,
            onTap: () => _showDataUsageDialog(context),
          ),

          const SizedBox(height: 24),

          // Content preferences
          _buildSectionHeader('Content Preferences'),
          _PreferenceTile(
            iconAsset: 'assets/icons/privacy.svg',
            title: 'Sensitive Content',
            subtitle: _prefs.contentPrefsLabel,
            onTap: () => _showContentPrefsDialog(context),
          ),

          const SizedBox(height: 24),

          // Language
          _buildSectionHeader('Language & Region'),
          _PreferenceTile(
            iconAsset: 'assets/icons/language.svg',
            title: 'Language',
            subtitle: _prefs.language.toUpperCase(),
            onTap: () => _showLanguageDialog(context),
          ),

          const SizedBox(height: 24),

          // Accessibility
          _buildSectionHeader('Accessibility'),
          _SettingsSwitchTile(
            iconAsset: 'assets/icons/settings.svg',
            title: 'Reduce Motion',
            subtitle: 'Minimize animations and transitions',
            value: _prefs.reducedMotion,
            onChanged: (v) async {
              await _prefs.setReducedMotion(v);
              setState(() {});
            },
          ),

          const SizedBox(height: 24),

          // Messaging
          _buildSectionHeader('Messaging'),
          _PreferenceTile(
            iconAsset: 'assets/icons/chat.svg',
            title: 'Typing Indicator',
            subtitle: 'Customize the message people see while you type',
            onTap: () => context.go(SparrowConstants.routeTypingIndicator),
          ),

          const SizedBox(height: 24),

          // Push notifications
          _buildSectionHeader('Push Notifications'),
          _SettingsSwitchTile(
            iconAsset: 'assets/icons/notification.svg',
            title: 'Push Notifications',
            subtitle:
                'Receive push notifications for flutters, comments, follows, mentions, tags, and shares.',
            value: _prefs.pushEnabled,
            onChanged: (v) async {
              await _prefs.setPushEnabled(v);
              if (v) {
                _requestPushPermission(context);
              }
              setState(() {});
            },
          ),

          const SizedBox(height: 32),

          Center(
            child: Text(
              '© 2024 ${SparrowConstants.appName}. All rights reserved.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: SparrowColors.textTertiary,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: SparrowColors.textSecondary,
        ),
      ),
    );
  }

  // -----------------------------------------------------------------------
  // Dialogs
  // -----------------------------------------------------------------------

  void _showThemeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _SingleChoiceDialog(
        title: 'Theme',
        current: _prefs.themeMode,
        options: const [
          ('system', 'System'),
          ('light', 'Light'),
          ('dark', 'Dark'),
        ],
        onSelected: (value) async {
          await _prefs.setThemeMode(value);
          if (mounted) setState(() {});
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showDataUsageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _SingleChoiceDialog(
        title: 'Data Usage',
        current: _prefs.dataUsage,
        options: const [
          ('low', 'Low (save data)'),
          ('standard', 'Standard'),
          ('high', 'High (best quality)'),
        ],
        onSelected: (value) async {
          await _prefs.setDataUsage(value);
          if (mounted) setState(() {});
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showContentPrefsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _SingleChoiceDialog(
        title: 'Sensitive Content',
        current: _prefs.contentPrefs,
        options: const [
          ('allow', 'Allow all content'),
          ('limit', 'Limit sensitive content'),
          ('hide', 'Hide sensitive content'),
        ],
        onSelected: (value) async {
          await _prefs.setContentPrefs(value);
          if (mounted) setState(() {});
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _SingleChoiceDialog(
        title: 'Language',
        current: _prefs.language,
        options: const [
          ('en', 'English'),
          ('es', 'Español'),
          ('fr', 'Français'),
          ('de', 'Deutsch'),
          ('pt', 'Português'),
          ('ar', 'العربية'),
        ],
        onSelected: (value) async {
          await _prefs.setLanguage(value);
          if (mounted) setState(() {});
          Navigator.pop(context);
        },
      ),
    );
  }

  void _requestPushPermission(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: SparrowColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusXLarge),
        ),
        title: const Text(
          'Enable Push Notifications?',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: const Text(
          'Sparrow would like to send you push notifications for flutters, '
          'comments, follows, mentions, tags, and shares. You can change this '
          'any time in Preferences or your device settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Not Now'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'Push notifications enabled. Grant permission in your device settings.',
                  ),
                  backgroundColor: SparrowColors.primary,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: SparrowColors.primary,
            ),
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }
}

/// A single preference row that opens a dialog on tap.
class _PreferenceTile extends StatelessWidget {
  final String iconAsset;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PreferenceTile({
    required this.iconAsset,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Semantics(
        container: true,
        label: '$title. $subtitle',
        hint: 'Double tap to change $title.',
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: SparrowColors.divider, width: 0.5),
              ),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  iconAsset,
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(SparrowColors.textSecondary, BlendMode.srcIn),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: SparrowColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                SvgPicture.asset(
                  'assets/icons/chevron_right.svg',
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(SparrowColors.textTertiary, BlendMode.srcIn),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A settings row with a switch.
class _SettingsSwitchTile extends StatelessWidget {
  final String iconAsset;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchTile({
    required this.iconAsset,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Semantics(
        container: true,
        label: '$title. $subtitle. Switch is currently ${value ? 'on' : 'off'}.',
        hint: 'Double tap to toggle $title.',
        button: true,
        child: InkWell(
          onTap: () => onChanged(!value),
          borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: SparrowColors.divider, width: 0.5),
              ),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  iconAsset,
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(SparrowColors.textSecondary, BlendMode.srcIn),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: SparrowColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: value,
                  onChanged: onChanged,
                  activeColor: SparrowColors.primary,
                  activeTrackColor: SparrowColors.primary.withValues(alpha: 0.3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A dialog presenting a single-choice list of options.
class _SingleChoiceDialog extends StatelessWidget {
  final String title;
  final String current;
  final List<(String, String)> options;
  final ValueChanged<String> onSelected;

  const _SingleChoiceDialog({
    required this.title,
    required this.current,
    required this.options,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: SparrowColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusXLarge),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: options.length,
          itemBuilder: (context, index) {
            final (value, label) = options[index];
            final isSelected = value == current;
            return ListTile(
              leading: isSelected
                  ? const Icon(Icons.check_circle, color: SparrowColors.primary)
                  : null,
              title: Text(
                label,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? SparrowColors.textPrimary : SparrowColors.textSecondary,
                ),
              ),
              onTap: () => onSelected(value),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
