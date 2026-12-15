import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/core/utils/chirp_sort.dart';

void main() {
  group('sortChirpsForProfile', () {
    test('places pinned Chirps before newer unpinned Chirps', () {
      final chirps = <Map<String, dynamic>>[
        {'id': 'recent', 'created_at': '2026-11-22T12:00:00Z', 'pinned_at': null},
        {'id': 'pinned', 'created_at': '2026-11-20T12:00:00Z', 'pinned_at': '2026-11-21T12:00:00Z'},
      ];

      sortChirpsForProfile(chirps);

      expect(chirps.map((chirp) => chirp['id']), ['pinned', 'recent']);
    });

    test('orders pinned items by pin time and unpinned items by creation time', () {
      final chirps = <Map<String, dynamic>>[
        {'id': 'old', 'created_at': '2026-11-18T12:00:00Z', 'pinned_at': null},
        {'id': 'pin-old', 'created_at': '2026-11-22T12:00:00Z', 'pinned_at': '2026-11-20T12:00:00Z'},
        {'id': 'new', 'created_at': '2026-11-21T12:00:00Z', 'pinned_at': null},
        {'id': 'pin-new', 'created_at': '2026-11-19T12:00:00Z', 'pinned_at': '2026-11-22T12:00:00Z'},
      ];

      sortChirpsForProfile(chirps);

      expect(chirps.map((chirp) => chirp['id']), ['pin-new', 'pin-old', 'new', 'old']);
    });
  });
}
