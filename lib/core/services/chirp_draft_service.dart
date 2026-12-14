import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Device-local storage for unfinished Chirp compositions.
class ChirpDraftService {
  ChirpDraftService._();
  static final ChirpDraftService instance = ChirpDraftService._();

  static const _fileName = 'chirp_drafts.json';

  Future<File> _draftFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }

  Future<List<Map<String, dynamic>>> getDrafts() async {
    final file = await _draftFile();
    if (!await file.exists()) return [];
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((draft) => Map<String, dynamic>.from(draft))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveDraft({
    required String id,
    required String caption,
    required String location,
    required List<String> mediaPaths,
    required Map<String, String> altTexts,
  }) async {
    final directory = await getApplicationDocumentsDirectory();
    final mediaDirectory = Directory('${directory.path}/chirp_draft_media/$id');
    await mediaDirectory.create(recursive: true);

    final copiedMedia = <Map<String, dynamic>>[];
    final retainedPaths = <String>{};
    for (var index = 0; index < mediaPaths.length; index++) {
      final source = File(mediaPaths[index]);
      if (!await source.exists()) continue;
      final extension = source.path.contains('.')
          ? source.path.split('.').last.toLowerCase()
          : 'jpg';
      final destination = File('${mediaDirectory.path}/$index.$extension');
      if (source.absolute.path != destination.absolute.path) {
        await source.copy(destination.path);
      }
      retainedPaths.add(destination.path);
      copiedMedia.add({
        'path': destination.path,
        'alt_text': altTexts[mediaPaths[index]] ?? '',
      });
    }

    for (final entity in await mediaDirectory.list().toList()) {
      if (entity is File && !retainedPaths.contains(entity.path)) {
        await entity.delete();
      }
    }

    final drafts = await getDrafts();
    final now = DateTime.now().toIso8601String();
    final draft = <String, dynamic>{
      'id': id,
      'caption': caption,
      'location': location,
      'media': copiedMedia,
      'updated_at': now,
    };
    final index = drafts.indexWhere((item) => item['id'] == id);
    if (index == -1) {
      drafts.insert(0, draft);
    } else {
      drafts[index] = draft;
    }
    await (await _draftFile()).writeAsString(jsonEncode(drafts));
  }

  Future<void> deleteDraft(String id) async {
    final drafts = await getDrafts();
    drafts.removeWhere((draft) => draft['id'] == id);
    await (await _draftFile()).writeAsString(jsonEncode(drafts));
    final directory = await getApplicationDocumentsDirectory();
    final mediaDirectory = Directory('${directory.path}/chirp_draft_media/$id');
    if (await mediaDirectory.exists()) await mediaDirectory.delete(recursive: true);
  }
}
