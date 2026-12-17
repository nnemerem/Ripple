import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/core/utils/reel_watch_progress.dart';

void main() {
  group('reachedHighReelCompletion', () {
    test('requires at least 70 percent of a known duration', () {
      expect(
        reachedHighReelCompletion(
          position: const Duration(milliseconds: 699),
          duration: const Duration(seconds: 1),
        ),
        isFalse,
      );
      expect(
        reachedHighReelCompletion(
          position: const Duration(milliseconds: 700),
          duration: const Duration(seconds: 1),
        ),
        isTrue,
      );
    });

    test('ignores unknown duration and invalid thresholds', () {
      expect(
        reachedHighReelCompletion(
          position: const Duration(seconds: 1),
          duration: Duration.zero,
        ),
        isFalse,
      );
      expect(
        reachedHighReelCompletion(
          position: const Duration(seconds: 1),
          duration: const Duration(seconds: 1),
          threshold: 1.1,
        ),
        isFalse,
      );
    });
  });
}
