import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/config/constants.dart';

void main() {
  group('SparrowConstants.appInfo', () {
    test('appName is Sparrow', () {
      expect(SparrowConstants.appName, 'Sparrow');
    });

    test('appVersion is 1.0.0', () {
      expect(SparrowConstants.appVersion, '1.0.0');
    });
  });

  group('SparrowConstants.tables', () {
    test('table names are non-empty strings', () {
      expect(SparrowConstants.tableProfiles, isNotEmpty);
      expect(SparrowConstants.tableChirps, isNotEmpty);
      expect(SparrowConstants.tableReels, isNotEmpty);
      expect(SparrowConstants.tableFollows, isNotEmpty);
      expect(SparrowConstants.tableChirpComments, isNotEmpty);
      expect(SparrowConstants.tableReelComments, isNotEmpty);
    });

    test('reaction tables are defined', () {
      expect(SparrowConstants.tableChirpCommentReactions, 'post_comment_reactions');
      expect(SparrowConstants.tableReelCommentReactions, 'reel_comment_reactions');
    });

    test('privacy tables are defined', () {
      expect(SparrowConstants.tableBlockedAccounts, 'blocked_accounts');
      expect(SparrowConstants.tableRestrictedAccounts, 'restricted_accounts');
    });
  });

  group('SparrowConstants.pagination', () {
    test('defaultPageSize is 20', () {
      expect(SparrowConstants.defaultPageSize, 20);
    });

    test('maxPageSize is 50', () {
      expect(SparrowConstants.maxPageSize, 50);
    });
  });
}
