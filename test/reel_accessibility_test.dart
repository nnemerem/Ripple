import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/core/utils/reel_accessibility.dart';

void main() {
  group('reel accessibility descriptions', () {
    test('trims optional descriptions and normalizes blanks to null', () {
      expect(normalizeReelDescription('  A person waves at sunset.  '),
          'A person waves at sunset.');
      expect(normalizeReelDescription('  '), isNull);
      expect(normalizeReelDescription(null), isNull);
    });

    test('limits descriptions to 500 characters', () {
      expect(normalizeReelDescription('x' * 600), 'x' * 500);
    });

    test('uses explicit description, then caption, then a useful default', () {
      expect(
        reelAccessibleLabel(description: '  A dog runs  ', caption: 'Dog video'),
        'A dog runs',
      );
      expect(reelAccessibleLabel(caption: '  At the beach  '), 'Reel: At the beach');
      expect(reelAccessibleLabel(), 'Reel video');
    });
  });
}
