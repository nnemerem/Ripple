import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/config/notification_preferences.dart';

void main() {
  group('NotificationPreferences.defaults', () {
    test('all categories enabled by default', () {
      final prefs = NotificationPreferences();
      expect(prefs.postLikes, isTrue);
      expect(prefs.reelLikes, isTrue);
      expect(prefs.postComments, isTrue);
      expect(prefs.reelComments, isTrue);
      expect(prefs.follows, isTrue);
      expect(prefs.mentions, isTrue);
      expect(prefs.tags, isTrue);
      expect(prefs.shares, isTrue);
      expect(prefs.pushEnabled, isTrue);
    });
  });

  group('NotificationPreferences.toMap', () {
    test('returns all notification type keys', () {
      final prefs = NotificationPreferences();
      final map = prefs.toMap();
      expect(map, isA<Map<String, bool>>());
      expect(map['post_like'], isTrue);
      expect(map['reel_like'], isTrue);
      expect(map['post_comment'], isTrue);
      expect(map['reel_comment'], isTrue);
      expect(map['follow'], isTrue);
      expect(map['mention'], isTrue);
      expect(map['tag'], isTrue);
      expect(map['share'], isTrue);
      expect(map['push_enabled'], isTrue);
    });
  });

  group('NotificationPreferences.isEnabled', () {
    test('returns true for all types by default', () {
      final prefs = NotificationPreferences();
      expect(prefs.isEnabled('post_like'), isTrue);
      expect(prefs.isEnabled('reel_like'), isTrue);
      expect(prefs.isEnabled('post_comment'), isTrue);
      expect(prefs.isEnabled('reel_comment'), isTrue);
      expect(prefs.isEnabled('follow'), isTrue);
      expect(prefs.isEnabled('mention'), isTrue);
      expect(prefs.isEnabled('tag'), isTrue);
      expect(prefs.isEnabled('share'), isTrue);
      expect(prefs.isEnabled('unknown_type'), isTrue);
    });

    test('returns false when disabled and keeps mentions distinct from tags', () {
      final prefs = NotificationPreferences(
        postLikes: false,
        follows: false,
        mentions: false,
        tags: true,
      );
      expect(prefs.isEnabled('post_like'), isFalse);
      expect(prefs.isEnabled('follow'), isFalse);
      expect(prefs.isEnabled('mention'), isFalse);
      expect(prefs.isEnabled('tag'), isTrue);
      expect(prefs.isEnabled('reel_like'), isTrue); // unrelated still on
    });
  });

  group('NotificationPreferences.fromMap', () {
    test('parses all fields from map', () {
      final prefs = NotificationPreferences.fromMap({
        'post_like': false,
        'reel_like': true,
        'post_comment': false,
        'reel_comment': true,
        'follow': false,
        'mention': true,
        'tag': false,
        'share': true,
        'push_enabled': false,
      });
      expect(prefs.postLikes, isFalse);
      expect(prefs.reelLikes, isTrue);
      expect(prefs.postComments, isFalse);
      expect(prefs.reelComments, isTrue);
      expect(prefs.follows, isFalse);
      expect(prefs.mentions, isTrue);
      expect(prefs.tags, isFalse);
      expect(prefs.shares, isTrue);
      expect(prefs.pushEnabled, isFalse);
    });

    test('defaults missing fields to true', () {
      final prefs = NotificationPreferences.fromMap({});
      expect(prefs.postLikes, isTrue);
      expect(prefs.pushEnabled, isTrue);
    });
  });
}
