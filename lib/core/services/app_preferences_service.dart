import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

/// App-wide user preferences persisted locally via Hive.
///
/// Covers theme mode, data usage, content preferences, language,
/// accessibility settings, and notification preferences. Hive-backed local
/// storage keeps these choices available across app restarts.
class AppPreferencesService {
  AppPreferencesService._internal();
  static final AppPreferencesService _instance = AppPreferencesService._internal();
  factory AppPreferencesService() => _instance;

  bool _initialized = false;
  bool get isInitialized => _initialized;

  Box? _prefsBox;

  /// Theme mode: 'system', 'light', or 'dark'.
  String get themeMode => _readString('theme_mode', 'system');

  /// Data usage: 'low', 'standard', or 'high'.
  String get dataUsage => _readString('data_usage', 'standard');

  /// Content preferences: 'allow', 'limit', or 'hide' sensitive content.
  String get contentPrefs => _readString('content_prefs', 'allow');

  /// Language code, e.g. 'en', 'es', 'fr'.
  String get language => _readString('language', 'en');

  /// Accessibility: reduced motion on/off.
  bool get reducedMotion => _readBool('reduced_motion', false);

  /// Whether push notifications are enabled at the app level.
  bool get pushEnabled => _readBool('push_enabled', true);

  /// Notification-category preferences persisted on this device.
  Map<String, bool> get notificationPreferences => {
    'post_like': _readBool('notification_post_like', true),
    'reel_like': _readBool('notification_reel_like', true),
    'post_comment': _readBool('notification_post_comment', true),
    'reel_comment': _readBool('notification_reel_comment', true),
    'follow': _readBool('notification_follow', true),
    'mention': _readBool('notification_mention', true),
    'tag': _readBool('notification_tag', true),
    'share': _readBool('notification_share', true),
    'push_enabled': pushEnabled,
  };

  Future<void> setNotificationPreferences(Map<String, bool> values) async {
    for (final entry in values.entries) {
      if (entry.key == 'push_enabled') {
        await setPushEnabled(entry.value);
      } else {
        await _writeBool('notification_${entry.key}', entry.value);
      }
    }
  }

  String get typingIndicatorText => _readString('typing_indicator_text', 'is typing...');
  String get typingIndicatorEmoji => _readString('typing_indicator_emoji', '');
  String get typingIndicatorAnimation => _readString('typing_indicator_animation', 'dots');
  String get typingIndicatorColor => _readString('typing_indicator_color', '#FF6B35');
  String get commentSortMode => _readString('comment_sort_mode', 'newest');

  List<String> get recentSearches {
    final value = _prefsBox?.get('recent_searches');
    if (value is! List) return const [];
    return value.whereType<String>().toList();
  }

  /// Post ids the user chose to hide from their feed on this device.
  List<String> get hiddenChirpIds {
    final value = _prefsBox?.get('hidden_chirp_ids');
    if (value is! List) return const [];
    return value.whereType<String>().toList();
  }

  /// Initialise Hive and open the preferences box.
  Future<void> init() async {
    if (_initialized) return;

    final dir = await getApplicationDocumentsDirectory();
    Hive.init(dir.path);

    _prefsBox = await Hive.openBox('app_preferences');

    _initialized = true;
  }

  /// Close the preferences box.
  Future<void> close() async {
    await _prefsBox?.close();
    _initialized = false;
  }

  String _readString(String key, String defaultValue) {
    final value = _prefsBox?.get(key) as String?;
    return value ?? defaultValue;
  }

  bool _readBool(String key, bool defaultValue) {
    final value = _prefsBox?.get(key) as bool?;
    return value ?? defaultValue;
  }

  Future<void> _writeString(String key, String value) async {
    await _prefsBox?.put(key, value);
  }

  Future<void> _writeBool(String key, bool value) async {
    await _prefsBox?.put(key, value);
  }

  // ---------------------------------------------------------------------------
  // Theme mode
  // ---------------------------------------------------------------------------

  Future<void> setThemeMode(String mode) async {
    await _writeString('theme_mode', mode);
  }

  /// Resolves the stored theme mode to a [ThemeMode].
  ThemeMode resolveThemeMode() {
    switch (themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  // ---------------------------------------------------------------------------
  // Data usage
  // ---------------------------------------------------------------------------

  Future<void> setDataUsage(String usage) async {
    await _writeString('data_usage', usage);
  }

  // ---------------------------------------------------------------------------
  // Content preferences
  // ---------------------------------------------------------------------------

  Future<void> setContentPrefs(String prefs) async {
    await _writeString('content_prefs', prefs);
  }

  // ---------------------------------------------------------------------------
  // Language
  // ---------------------------------------------------------------------------

  Future<void> setLanguage(String code) async {
    await _writeString('language', code);
  }

  // ---------------------------------------------------------------------------
  // Accessibility
  // ---------------------------------------------------------------------------

  Future<void> setReducedMotion(bool value) async {
    await _writeBool('reduced_motion', value);
  }

  // ---------------------------------------------------------------------------
  // Push notifications
  // ---------------------------------------------------------------------------

  Future<void> setPushEnabled(bool value) async {
    await _writeBool('push_enabled', value);
  }

  Future<void> setTypingIndicatorText(String value) async {
    await _writeString('typing_indicator_text', value.trim().isEmpty ? 'is typing...' : value.trim());
  }

  Future<void> setTypingIndicatorEmoji(String value) async {
    await _writeString('typing_indicator_emoji', value);
  }

  Future<void> setTypingIndicatorAnimation(String value) async {
    await _writeString('typing_indicator_animation', value);
  }

  Future<void> setTypingIndicatorColor(String value) async {
    await _writeString('typing_indicator_color', value);
  }

  Future<void> setRecentSearches(List<String> searches) async {
    await _prefsBox?.put('recent_searches', searches.take(10).toList());
  }

  Future<void> setHiddenChirpIds(Iterable<String> ids) async {
    final uniqueIds = ids.toSet().toList();
    if (uniqueIds.length > 500) {
      uniqueIds.removeRange(0, uniqueIds.length - 500);
    }
    await _prefsBox?.put('hidden_chirp_ids', uniqueIds);
  }

  Future<void> setCommentSortMode(String mode) async {
    if (!const {'newest', 'top', 'oldest'}.contains(mode)) return;
    await _writeString('comment_sort_mode', mode);
  }

  /// Returns a human-readable label for the current theme mode.
  String get themeModeLabel {
    switch (themeMode) {
      case 'light':
        return 'Light';
      case 'dark':
        return 'Dark';
      case 'system':
      default:
        return 'System';
    }
  }

  /// Returns a human-readable label for the current data usage setting.
  String get dataUsageLabel {
    switch (dataUsage) {
      case 'low':
        return 'Low (save data)';
      case 'high':
        return 'High (best quality)';
      case 'standard':
      default:
        return 'Standard';
    }
  }

  /// Returns a human-readable label for the current content preference.
  String get contentPrefsLabel {
    switch (contentPrefs) {
      case 'limit':
        return 'Limit sensitive content';
      case 'hide':
        return 'Hide sensitive content';
      case 'allow':
      default:
        return 'Allow all content';
    }
  }
}

/// Returns the resolved [ThemeMode] from stored preferences.
ThemeMode storedThemeMode() => AppPreferencesService().resolveThemeMode();
