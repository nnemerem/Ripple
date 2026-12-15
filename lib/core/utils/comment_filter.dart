List<Map<String, dynamic>> filterComments(
  List<Map<String, dynamic>> comments, {
  required String query,
}) {
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) return List<Map<String, dynamic>>.from(comments);
  return comments.where((comment) {
    final profile = comment['profiles'];
    final name = profile is Map
        ? '${profile['display_name'] ?? ''} ${profile['username'] ?? ''}'
        : '';
    final content = comment['content']?.toString() ?? '';
    return '$name $content'.toLowerCase().contains(normalizedQuery);
  }).toList();
}
