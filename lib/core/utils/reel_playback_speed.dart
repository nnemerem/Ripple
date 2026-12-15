const List<double> reelPlaybackSpeeds = [1, 1.25, 1.5, 2];

double nextReelPlaybackSpeed(double current) {
  final index = reelPlaybackSpeeds.indexOf(current);
  return reelPlaybackSpeeds[(index + 1) % reelPlaybackSpeeds.length];
}
