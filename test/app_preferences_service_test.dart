import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/core/services/app_preferences_service.dart';

void main() {
  group('AppPreferencesService.themeMode', () {
    test('defaults to system', () {
      final prefs = AppPreferencesService();
      expect(prefs.themeMode, 'system');
    });

    test('themeModeLabel returns correct label', () {
      final prefs = AppPreferencesService();
      expect(prefs.themeModeLabel, 'System');
    });

    test('resolveThemeMode returns ThemeMode.system by default', () {
      final prefs = AppPreferencesService();
      expect(prefs.resolveThemeMode(), ThemeMode.system);
    });
  });

  group('AppPreferencesService.dataUsage', () {
    test('defaults to standard', () {
      final prefs = AppPreferencesService();
      expect(prefs.dataUsage, 'standard');
    });

    test('dataUsageLabel returns correct label', () {
      final prefs = AppPreferencesService();
      expect(prefs.dataUsageLabel, 'Standard');
    });
  });

  group('AppPreferencesService.contentPrefs', () {
    test('defaults to allow', () {
      final prefs = AppPreferencesService();
      expect(prefs.contentPrefs, 'allow');
    });

    test('contentPrefsLabel returns correct label', () {
      final prefs = AppPreferencesService();
      expect(prefs.contentPrefsLabel, 'Allow all content');
    });
  });

  group('AppPreferencesService.language', () {
    test('defaults to en', () {
      final prefs = AppPreferencesService();
      expect(prefs.language, 'en');
    });
  });

  group('AppPreferencesService.reducedMotion', () {
    test('defaults to false', () {
      final prefs = AppPreferencesService();
      expect(prefs.reducedMotion, false);
    });
  });

  group('AppPreferencesService.pushEnabled', () {
    test('defaults to true', () {
      final prefs = AppPreferencesService();
      expect(prefs.pushEnabled, true);
    });
  });

  group('AppPreferencesService.notificationPreferences', () {
    test('defaults all categories and push to enabled', () {
      final values = AppPreferencesService().notificationPreferences;
      expect(values.keys, containsAll([
        'post_like', 'reel_like', 'post_comment', 'reel_comment',
        'follow', 'mention', 'tag', 'share', 'push_enabled',
      ]));
      expect(values.values.every((enabled) => enabled), isTrue);
    });
  });

  group('AppPreferencesService.commentSortMode', () {
    test('defaults to newest first', () {
      expect(AppPreferencesService().commentSortMode, 'newest');
    });
  });

  group('AppPreferencesService.recentSearches', () {
    test('defaults to an empty history', () {
      expect(AppPreferencesService().recentSearches, isEmpty);
    });
  });

  group('AppPreferencesService.hiddenChirpIds', () {
    test('defaults to no hidden posts', () {
      expect(AppPreferencesService().hiddenChirpIds, isEmpty);
    });
  });

  group('AppPreferencesService.typingIndicator', () {
    test('defaults to the standard typing label and animation', () {
      final prefs = AppPreferencesService();
      expect(prefs.typingIndicatorText, 'is typing...');
      expect(prefs.typingIndicatorEmoji, '');
      expect(prefs.typingIndicatorAnimation, 'dots');
      expect(prefs.typingIndicatorColor, '#FF6B35');
    });
  });
}
