/// Sorts a profile's Chirps with pinned items first, preserving newest-first order.
void sortChirpsForProfile(List<Map<String, dynamic>> chirps) {
  DateTime timeOf(Map<String, dynamic> item, String key) =>
      DateTime.tryParse(item[key] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);

  chirps.sort((a, b) {
    final aPinnedAt = a['pinned_at'];
    final bPinnedAt = b['pinned_at'];
    final aPinned = aPinnedAt != null;
    final bPinned = bPinnedAt != null;
    if (aPinned != bPinned) return aPinned ? -1 : 1;
    if (aPinned) {
      final pinOrder = timeOf(b, 'pinned_at').compareTo(timeOf(a, 'pinned_at'));
      if (pinOrder != 0) return pinOrder;
    }
    return timeOf(b, 'created_at').compareTo(timeOf(a, 'created_at'));
  });
}
