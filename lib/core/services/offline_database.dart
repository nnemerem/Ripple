import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

/// Local offline database powered by Hive.
///
/// Caches chirps, profiles, and other read-only data so the app can show
/// previously-fetched content when the device is offline.
class OfflineDatabase {
  OfflineDatabase._internal();
  static final OfflineDatabase _instance = OfflineDatabase._internal();
  factory OfflineDatabase() => _instance;

  bool _initialized = false;
  bool get isInitialized => _initialized;

  Box? _chirpsBox;
  Box? _profilesBox;
  Box? _reelsBox;

  /// Initialise Hive and open boxes. Must be called before any other method.
  Future<void> init() async {
    if (_initialized) return;

    final dir = await getApplicationDocumentsDirectory();
    Hive.init(dir.path);

    _chirpsBox = await Hive.openBox('chirps');
    _profilesBox = await Hive.openBox('profiles');
    _reelsBox = await Hive.openBox('reels');

    _initialized = true;
  }

  /// Close all boxes. Call on app shutdown.
  Future<void> close() async {
    await _chirpsBox?.close();
    await _profilesBox?.close();
    await _reelsBox?.close();
    _initialized = false;
  }

  // ---------------------------------------------------------------------------
  // Chirps
  // ---------------------------------------------------------------------------

  Future<void> cacheChirps(List<Map<String, dynamic>> chirps) async {
    final box = _chirpsBox;
    if (box == null) return;
    for (final chirp in chirps) {
      final id = chirp['id'] as String?;
      if (id != null) {
        await box.put(id, jsonEncode(chirp));
      }
    }
  }

  Map<String, dynamic>? getChirp(String chirpId) {
    final raw = _chirpsBox?.get(chirpId) as String?;
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  List<Map<String, dynamic>> getAllChirps() {
    final box = _chirpsBox;
    if (box == null) return [];
    return box.values
        .map((v) => jsonDecode(v as String) as Map<String, dynamic>)
        .toList();
  }

  Future<void> clearChirps() async {
    await _chirpsBox?.clear();
  }

  // ---------------------------------------------------------------------------
  // Profiles
  // ---------------------------------------------------------------------------

  Future<void> cacheProfiles(List<Map<String, dynamic>> profiles) async {
    final box = _profilesBox;
    if (box == null) return;
    for (final profile in profiles) {
      final id = profile['id'] as String?;
      if (id != null) {
        await box.put(id, jsonEncode(profile));
      }
    }
  }

  Map<String, dynamic>? getProfile(String userId) {
    final raw = _profilesBox?.get(userId) as String?;
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  List<Map<String, dynamic>> getAllProfiles() {
    final box = _profilesBox;
    if (box == null) return [];
    return box.values
        .map((v) => jsonDecode(v as String) as Map<String, dynamic>)
        .toList();
  }

  Future<void> clearProfiles() async {
    await _profilesBox?.clear();
  }

  // ---------------------------------------------------------------------------
  // Reels
  // ---------------------------------------------------------------------------

  Future<void> cacheReels(List<Map<String, dynamic>> reels) async {
    final box = _reelsBox;
    if (box == null) return;
    for (final reel in reels) {
      final id = reel['id'] as String?;
      if (id != null) {
        await box.put(id, jsonEncode(reel));
      }
    }
  }

  Map<String, dynamic>? getReel(String reelId) {
    final raw = _reelsBox?.get(reelId) as String?;
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  List<Map<String, dynamic>> getAllReels() {
    final box = _reelsBox;
    if (box == null) return [];
    return box.values
        .map((v) => jsonDecode(v as String) as Map<String, dynamic>)
        .toList();
  }

  Future<void> clearReels() async {
    await _reelsBox?.clear();
  }

  // ---------------------------------------------------------------------------
  // Utility
  // ---------------------------------------------------------------------------

  /// Returns the number of cached items across all boxes.
  int get cachedItemCount {
    return (_chirpsBox?.length ?? 0) +
        (_profilesBox?.length ?? 0) +
        (_reelsBox?.length ?? 0);
  }

  /// Clear everything. Useful on logout.
  Future<void> clearAll() async {
    await clearChirps();
    await clearProfiles();
    await clearReels();
  }
}
