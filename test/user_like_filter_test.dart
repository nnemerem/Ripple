import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/core/utils/user_like_filter.dart';

void main() {
  group('filterLikesForUser', () {
    test('retains only the current user row', () {
      final result = filterLikesForUser([
        {'user_id': 'viewer'},
        {'user_id': 'another-user'},
      ], userId: 'viewer');
      expect(result, [
        {'user_id': 'viewer'},
      ]);
    });

    test('returns empty for no viewer or malformed relation', () {
      expect(filterLikesForUser([{'user_id': 'viewer'}], userId: null), isEmpty);
      expect(filterLikesForUser(null, userId: 'viewer'), isEmpty);
      expect(filterLikesForUser('not a relation', userId: 'viewer'), isEmpty);
    });
  });
}
