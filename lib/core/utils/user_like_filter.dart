/// Keeps only the current viewer's like rows from an embedded PostgREST
/// relation. A missing/unauthenticated viewer always means "not liked".
List<Map<String, dynamic>> filterLikesForUser(
  Object? relation, {
  required String? userId,
}) {
  if (userId == null || relation is! List) return const [];
  return relation
      .whereType<Map>()
      .where((like) => like['user_id'] == userId)
      .map((like) => Map<String, dynamic>.from(like))
      .toList();
}
