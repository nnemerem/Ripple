import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/core/utils/reel_playback_speed.dart';

void main() {
  test('cycles through supported Reel playback speeds and wraps to normal', () {
    expect(reelPlaybackSpeeds, [1, 1.25, 1.5, 2]);
    expect(nextReelPlaybackSpeed(1), 1.25);
    expect(nextReelPlaybackSpeed(1.25), 1.5);
    expect(nextReelPlaybackSpeed(1.5), 2);
    expect(nextReelPlaybackSpeed(2), 1);
  });

  test('unknown speed safely advances to normal speed', () {
    expect(nextReelPlaybackSpeed(0.75), 1);
  });
}
