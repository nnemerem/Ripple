import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/core/utils/for_you_post_mapper.dart';

void main() {
  group('mapForYouPostRows', () {
    test('maps RPC post fields and engagement counts into feed-card shape', () {
      final posts = mapForYouPostRows([
        {
          'post': {
            'id': 'post-1',
            'user_id': 'author-1',
            'caption': 'A morning walk',
            'profiles': {'username': 'birdwatcher'},
          },
          'like_count': 14,
          'comment_count': 3,
          'viewer_liked': true,
        },
      ], viewerId: 'viewer-1');

      expect(posts, hasLength(1));
      expect(posts.single['id'], 'post-1');
      expect(posts.single['flutters'], {'count': 14});
      expect(posts.single['comments'], {'count': 3});
      expect(posts.single['is_liked'], [{'user_id': 'viewer-1'}]);
    });

    test('does not mark a post liked for anonymous/no viewer', () {
      final posts = mapForYouPostRows([
        {
          'post': {'id': 'post-1'},
          'like_count': 0,
          'comment_count': 0,
          'viewer_liked': true,
        },
      ], viewerId: null);
      expect(posts.single['is_liked'], isEmpty);
    });

    test('returns empty for a non-list RPC response', () {
      expect(mapForYouPostRows(null, viewerId: 'viewer-1'), isEmpty);
    });
  });
}
