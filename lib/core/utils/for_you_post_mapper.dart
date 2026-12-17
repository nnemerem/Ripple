/// Converts rows from `get_for_you_posts` into the shape consumed by feed
/// cards. Kept pure so the RPC contract can be tested without Supabase.
List<Map<String, dynamic>> mapForYouPostRows(
  Object? response, {
  required String? viewerId,
}) {
  if (response is! List) return const [];
  return response.whereType<Map>().map((row) {
    final post = Map<String, dynamic>.from(row['post'] as Map);
    post['flutters'] = {'count': row['like_count'] ?? 0};
    post['comments'] = {'count': row['comment_count'] ?? 0};
    post['is_liked'] = row['viewer_liked'] == true && viewerId != null
        ? [{'user_id': viewerId}]
        : <Map<String, dynamic>>[];
    return post;
  }).toList();
}
