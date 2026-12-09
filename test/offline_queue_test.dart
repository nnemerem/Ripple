import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/core/services/offline_queue.dart';

void main() {
  group('OfflineAction.serialization', () {
    test('toJson and fromJson round-trip', () {
      final action = OfflineAction(
        id: 'action-1',
        type: 'flutter_chirp',
        payload: {'chirpId': 'chirp-123', 'userId': 'user-456'},
        createdAt: DateTime(2026, 11, 22, 10, 30, 0),
      );

      final json = action.toJson();
      expect(json['id'], 'action-1');
      expect(json['type'], 'flutter_chirp');
      expect(json['payload'], {'chirpId': 'chirp-123', 'userId': 'user-456'});
      expect(json['createdAt'], '2026-11-22T10:30:00.000');

      final restored = OfflineAction.fromJson(json);
      expect(restored.id, action.id);
      expect(restored.type, action.type);
      expect(restored.payload, action.payload);
      expect(restored.createdAt, action.createdAt);
    });

    test('fromJson handles empty payload', () {
      final json = {
        'id': 'action-2',
        'type': 'unfollow_user',
        'payload': <String, dynamic>{},
        'createdAt': '2026-11-22T11:00:00.000',
      };
      final action = OfflineAction.fromJson(json);
      expect(action.id, 'action-2');
      expect(action.type, 'unfollow_user');
      expect(action.payload, isEmpty);
    });
  });

  group('OfflineAction.createdAt ordering', () {
    test('sorts by createdAt ascending', () {
      final actions = [
        OfflineAction(
          id: 'a3', type: 't', payload: {}, createdAt: DateTime(2026, 11, 22, 12),
        ),
        OfflineAction(
          id: 'a1', type: 't', payload: {}, createdAt: DateTime(2026, 11, 22, 10),
        ),
        OfflineAction(
          id: 'a2', type: 't', payload: {}, createdAt: DateTime(2026, 11, 22, 11),
        ),
      ];

      actions.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      expect(actions[0].id, 'a1');
      expect(actions[1].id, 'a2');
      expect(actions[2].id, 'a3');
    });
  });
}
