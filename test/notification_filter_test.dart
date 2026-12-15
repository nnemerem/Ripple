import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/core/utils/notification_filter.dart';

void main() {
  final notifications = <Map<String, dynamic>>[
    {'type': 'post_like', 'title': 'A fluttered your post', 'body': 'Nice!', 'is_read': false},
    {'type': 'follow', 'title': 'B followed you', 'body': '', 'is_read': true},
    {'type': 'story_reaction', 'title': 'C reacted to your story', 'body': '🔥', 'is_read': false},
    {'type': 'profile_review', 'title': 'New review', 'body': 'Lovely profile', 'is_read': false},
    {'type': 'post_comment', 'title': 'D commented', 'body': 'Great shot', 'is_read': true},
    {'type': 'mention', 'title': 'E mentioned you', 'body': 'Hello', 'is_read': true},
  ];

  test('filters by unread and notification category', () {
    expect(filterNotifications(notifications, category: 'unread'), hasLength(3));
    expect(filterNotifications(notifications, category: 'follows').single['type'], 'follow');
    expect(
      filterNotifications(notifications, category: 'likes').map((item) => item['type']).toList(),
      ['post_like', 'story_reaction'],
    );
    expect(filterNotifications(notifications, category: 'comments').single['type'], 'post_comment');
    expect(filterNotifications(notifications, category: 'mentions').single['type'], 'mention');
    expect(filterNotifications(notifications, category: 'stories').single['type'], 'story_reaction');
    expect(filterNotifications(notifications, category: 'reviews').single['type'], 'profile_review');
  });

  test('search is case-insensitive and composes with category filters', () {
    expect(
      filterNotifications(notifications, category: 'all', query: 'LOVELY').single['type'],
      'profile_review',
    );
    expect(
      filterNotifications(notifications, category: 'unread', query: 'nice').single['type'],
      'post_like',
    );
    expect(filterNotifications(notifications, category: 'follows', query: 'missing'), isEmpty);
  });
}
