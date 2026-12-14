String? normalizeReelDescription(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed.length <= 500 ? trimmed : trimmed.substring(0, 500).trimRight();
}

String reelAccessibleLabel({String? description, String? caption}) {
  final explicitDescription = normalizeReelDescription(description);
  if (explicitDescription != null) return explicitDescription;
  final captionText = caption?.trim();
  if (captionText != null && captionText.isNotEmpty) return 'Reel: $captionText';
  return 'Reel video';
}
