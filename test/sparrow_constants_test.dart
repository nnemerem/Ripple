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

    test('appBundleId is set', () {
      expect(SparrowConstants.appBundleId, isNotEmpty);
    });
  });

  group('SparrowConstants.tables', () {
    test('table names are non-empty strings', () {
      expect(SparrowConstants.tableProfiles, isNotEmpty);
      expect(SparrowConstants.tableChirps, isNotEmpty);
      expect(SparrowConstants.tableReels, isNotEmpty);
      expect(SparrowConstants.tableStoryReactions, 'story_reactions');
      expect(SparrowConstants.tableStoryPollVotes, 'story_poll_votes');
      expect(SparrowConstants.tableStoryQuestionResponses, 'story_question_responses');
      expect(SparrowConstants.tableProfileReviews, 'profile_reviews');
      expect(SparrowConstants.tableProfileReviewHelpfulVotes, 'profile_review_helpful_votes');
      expect(SparrowConstants.tableFollows, isNotEmpty);
      expect(SparrowConstants.tableFollowRequests, 'follow_requests');
      expect(SparrowConstants.tableCloseFriends, 'close_friends');
      expect(SparrowConstants.tableFavoriteAccounts, 'favorite_accounts');
      expect(SparrowConstants.tableCommentTypingIndicators, 'comment_typing_indicators');
      expect(SparrowConstants.routeFollowRequests, '/profile/follow-requests');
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

    test('privacy and safety tables are defined', () {
      expect(SparrowConstants.tableHiddenWords, 'hidden_words');
      expect(SparrowConstants.tableCommentFilters, 'comment_filters');
    });
  });

  group('SparrowConstants.routes', () {
    test('auth routes are defined', () {
      expect(SparrowConstants.routeSplash, '/splash');
      expect(SparrowConstants.routeLogin, '/login');
      expect(SparrowConstants.routeRegister, '/register');
      expect(SparrowConstants.routeVerifyEmail, '/verify-email');
    });

    test('navigation routes are defined', () {
      expect(SparrowConstants.routeFeed, '/feed');
      expect(SparrowConstants.routeReels, '/reels');
      expect(SparrowConstants.routeExplore, '/explore');
      expect(SparrowConstants.routeDms, '/dms');
      expect(SparrowConstants.routeProfile, '/profile');
      expect(SparrowConstants.routeSettings, '/profile/settings');
    });

    test('privacy and safety routes are defined', () {
      expect(SparrowConstants.routeHiddenWords, '/profile/hidden-words');
      expect(SparrowConstants.routeCommentFilters, '/profile/comment-filters');
      expect(SparrowConstants.routeCloseFriends, '/profile/close-friends');
      expect(SparrowConstants.routeFavorites, '/profile/favorites');
    });

    test('legal routes are defined', () {
      expect(SparrowConstants.routeLegalPolicies, '/profile/legal');
      expect(SparrowConstants.routeLegalPolicy, '/profile/legal/:policy');
    });

    test('preferences routes are defined', () {
      expect(SparrowConstants.routeAppPreferences, '/profile/preferences');
      expect(SparrowConstants.routeTypingIndicator, '/profile/typing-indicator');
    });

    test('notification preferences route is defined', () {
      expect(SparrowConstants.routeNotificationPreferences,
          '/profile/notification-preferences');
    });
  });

  group('SparrowConstants.emailValidation', () {
    test('accepts modern long TLDs and plus aliases', () {
      expect(SparrowConstants.emailRegex.hasMatch('name+tag@example.technology'), isTrue);
    });

    test('rejects malformed email addresses', () {
      expect(SparrowConstants.emailRegex.hasMatch('not-an-email'), isFalse);
      expect(SparrowConstants.emailRegex.hasMatch('person@localhost'), isFalse);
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

  group('SparrowConstants.featureFlags', () {
    test('enableReels is true', () {
      expect(SparrowConstants.enableReels, isTrue);
    });

    test('enableStories is true', () {
      expect(SparrowConstants.enableStories, isTrue);
    });

    test('enableDms is true', () {
      expect(SparrowConstants.enableDms, isTrue);
    });

    test('enableSearch is true', () {
      expect(SparrowConstants.enableSearch, isTrue);
    });

    test('enableSaveChirps is true', () {
      expect(SparrowConstants.enableSaveChirps, isTrue);
    });
  });
}
