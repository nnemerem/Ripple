import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sparrow/services/supabase_service.dart';

/// A single queued offline action to be synced when connectivity returns.
class OfflineAction {
  final String id;
  final String type; // e.g. 'flutter_chirp', 'unflutter_chirp', 'create_comment', 'follow_user', 'unfollow_user'
  final Map<String, dynamic> payload;
  final DateTime createdAt;

  OfflineAction({
    required this.id,
    required this.type,
    required this.payload,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'payload': payload,
    'createdAt': createdAt.toIso8601String(),
  };

  factory OfflineAction.fromJson(Map<String, dynamic> json) => OfflineAction(
    id: json['id'] as String,
    type: json['type'] as String,
    payload: Map<String, dynamic>.from(json['payload'] as Map),
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

/// Queues actions performed while offline and replays them when the app
/// comes back online.
class OfflineQueue {
  OfflineQueue._internal();
  static final OfflineQueue _instance = OfflineQueue._internal();
  factory OfflineQueue() => _instance;

  bool _initialized = false;
  bool get isInitialized => _initialized;

  Box? _queueBox;

  /// Initialise Hive and open the queue box.
  Future<void> init() async {
    if (_initialized) return;

    final dir = await getApplicationDocumentsDirectory();
    Hive.init(dir.path);

    _queueBox = await Hive.openBox('offline_queue');

    _initialized = true;
  }

  /// Close the queue box.
  Future<void> close() async {
    await _queueBox?.close();
    _initialized = false;
  }

  /// Number of pending actions waiting to be synced.
  int get pendingCount => _queueBox?.length ?? 0;

  /// Add an action to the queue.
  Future<void> add(OfflineAction action) async {
    await _queueBox?.put(action.id, action.toJson());
  }

  /// Remove an action from the queue (after successful sync).
  Future<void> remove(String id) async {
    await _queueBox?.delete(id);
  }

  /// Get all queued actions in insertion order.
  List<OfflineAction> getAll() {
    final box = _queueBox;
    if (box == null) return [];
    return box.values
        .map((v) => OfflineAction.fromJson(Map<String, dynamic>.from(v as Map)))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  /// Clear all queued actions.
  Future<void> clear() async {
    await _queueBox?.clear();
  }

  /// Replay all queued actions through [supabaseService].
  ///
  /// Returns the number of actions successfully replayed.
  Future<int> replay(SupabaseService supabaseService) async {
    final actions = getAll();
    var replayed = 0;

    for (final action in actions) {
      try {
        await _replaySingle(action, supabaseService);
        await remove(action.id);
        replayed++;
      } catch (_) {
        // Leave the action in the queue; it will be retried next time.
      }
    }

    return replayed;
  }

  Future<void> _replaySingle(
    OfflineAction action,
    SupabaseService supabaseService,
  ) async {
    switch (action.type) {
      case 'flutter_chirp':
      case 'unflutter_chirp':
        // Flutter/unflutter a chirp — insert or delete from post_likes
        // Stub for future wiring when the UI enqueues offline actions.
        break;
      default:
        // Unknown action type — skip but don't fail the whole replay.
        break;
    }
  }
}
