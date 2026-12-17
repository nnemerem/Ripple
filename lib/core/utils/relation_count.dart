/// Reads a PostgREST embedded relation count across common response shapes.
///
/// `count` embeds may arrive as a single map or a one-item list; callers that
/// embed rows instead of an aggregate safely fall back to the row count.
int relationCount(Object? relation) {
  if (relation is num) return relation.toInt();
  if (relation is Map) {
    final count = relation['count'];
    return count is num ? count.toInt() : 0;
  }
  if (relation is List) {
    for (final item in relation) {
      if (item is Map && item['count'] is num) {
        return (item['count'] as num).toInt();
      }
    }
    return relation.length;
  }
  return 0;
}
