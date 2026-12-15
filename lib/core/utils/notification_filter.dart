const Map<String, Set<String>> notificationTypesByCategory = {
  'follows': {'follow', 'follow_request', 'follow_request_accepted'},
  'likes': {'flutter', 'post_like', 'reel_like', 'story_reaction'},
  'comments': {'comment', 'post_comment', 'reel_comment', 'story_question_response'},
  'mentions': {'mention', 'tag'},
  'reviews': {'profile_review'},
};

bool notificationMatchesCategory(Map<String, dynamic> notification, String category) {
  if (category == 'all') return true;
  if (category == 'unread') return notification['is_read'] != true;
  if (category == 'stories') {
    return const {'story_reaction', 'story_question_response'}.contains(notification['type']);
  }
  return notificationTypesByCategory[category]?.contains(notification['type']) ?? false;
}

List<Map<String, dynamic>> filterNotifications(
  List<Map<String, dynamic>> notifications, {
  required String category,
  String query = '',
}) {
  final normalizedQuery = query.trim().toLowerCase();
  return notifications.where((notification) {
    if (!notificationMatchesCategory(notification, category)) return false;
    if (normalizedQuery.isEmpty) return true;
    final searchable = [
      notification['title'],
      notification['body'],
      notification['type'],
    ].whereType<String>().join(' ').toLowerCase();
    return searchable.contains(normalizedQuery);
  }).toList();
}
