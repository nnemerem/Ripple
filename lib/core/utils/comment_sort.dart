/// Sorts top-level comments while always keeping pinned comments first.
void sortComments(
  List<Map<String, dynamic>> comments, {
  required String mode,
  required Map<String, int> likeCounts,
}) {
  DateTime createdAt(Map<String, dynamic> comment) =>
      DateTime.tryParse(comment['created_at'] as String? ?? '') ??
      DateTime.fromMillisecondsSinceEpoch(0);

  comments.sort((a, b) {
    final aPinned = a['is_pinned'] == true;
    final bPinned = b['is_pinned'] == true;
    if (aPinned != bPinned) return aPinned ? -1 : 1;

    if (mode == 'top') {
      final aLikes = likeCounts[a['id'] as String?] ?? 0;
      final bLikes = likeCounts[b['id'] as String?] ?? 0;
      final byLikes = bLikes.compareTo(aLikes);
      if (byLikes != 0) return byLikes;
    }

    final byDate = createdAt(a).compareTo(createdAt(b));
    return mode == 'oldest' ? byDate : -byDate;
  });
}
