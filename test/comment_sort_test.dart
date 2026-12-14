import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/core/utils/comment_sort.dart';

void main() {
  group('sortComments', () {
    final comments = <Map<String, dynamic>>[
      {'id': 'new', 'created_at': '2026-11-22T12:00:00Z'},
      {'id': 'pinned', 'created_at': '2026-11-18T12:00:00Z', 'is_pinned': true},
      {'id': 'old', 'created_at': '2026-11-19T12:00:00Z'},
      {'id': 'popular', 'created_at': '2026-11-20T12:00:00Z'},
    ];

    test('keeps pinned comments first and sorts newest first by default', () {
      final input = comments.map((comment) => Map<String, dynamic>.from(comment)).toList();
      sortComments(input, mode: 'newest', likeCounts: const {});
      expect(input.map((comment) => comment['id']), ['pinned', 'new', 'popular', 'old']);
    });

    test('sorts top comments by likes and uses recency for ties', () {
      final input = comments.map((comment) => Map<String, dynamic>.from(comment)).toList();
      sortComments(
        input,
        mode: 'top',
        likeCounts: const {'old': 4, 'popular': 4, 'new': 1},
      );
      expect(input.map((comment) => comment['id']), ['pinned', 'popular', 'old', 'new']);
    });

    test('supports oldest-first ordering without moving pinned comments down', () {
      final input = comments.map((comment) => Map<String, dynamic>.from(comment)).toList();
      sortComments(input, mode: 'oldest', likeCounts: const {});
      expect(input.map((comment) => comment['id']), ['pinned', 'old', 'popular', 'new']);
    });
  });
}
