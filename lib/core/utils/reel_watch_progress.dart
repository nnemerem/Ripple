/// True once a reel has been watched through the high-completion threshold.
/// Invalid or not-yet-known durations never count as a completion signal.
bool reachedHighReelCompletion({
  required Duration position,
  required Duration duration,
  double threshold = 0.70,
}) {
  if (duration <= Duration.zero || threshold <= 0 || threshold > 1) return false;
  final progress = position.inMicroseconds / duration.inMicroseconds;
  return progress >= threshold;
}
