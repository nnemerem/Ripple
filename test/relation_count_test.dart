import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/core/utils/relation_count.dart';

void main() {
  group('relationCount', () {
    test('reads a direct numeric count', () {
      expect(relationCount(12), 12);
    });

    test('reads map and PostgREST list aggregate shapes', () {
      expect(relationCount({'count': 7}), 7);
      expect(relationCount([
        {'count': 9},
      ]), 9);
    });

    test('counts embedded rows when there is no aggregate', () {
      expect(relationCount([{'id': 'a'}, {'id': 'b'}]), 2);
    });

    test('returns zero for absent or malformed relations', () {
      expect(relationCount(null), 0);
      expect(relationCount({'count': 'unknown'}), 0);
    });
  });
}
