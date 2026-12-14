import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Device-local storage for unfinished Chirp compositions.
class ChirpDraftService {
  ChirpDraftService._();
  static final ChirpDraftService instance = ChirpDraftService._();

  static const _fileName = 'chirp_drafts.json';
  static const _maxDrafts = 20;

  Future<File> _draftFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }

  Future<void> _writeDrafts(List<Map<String, dynamic>> drafts) async {
    final file = await _draftFile();
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(jsonEncode(drafts), flush: true);
    await temporary.rename(file.path);
  }

  Future<void> _deleteMediaDirectory(String id) async {
    final directory = await getApplicationDocumentsDirectory();
    final mediaDirectory = Directory('${directory.path}/chirp_draft_media/$id');
    if (await mediaDirectory.exists()) await mediaDirectory.delete(recursive: true);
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
    final drafts = await getDrafts();
    Map<String, dynamic>? previousDraft;
    for (final item in drafts) {
      if (item['id'] == id) {
        previousDraft = item;
        break;
      }
    }
    final previousMedia = previousDraft?['media'] as List? ?? const [];
    final mediaDirectory = Directory('${directory.path}/chirp_draft_media/$id');
    await mediaDirectory.create(recursive: true);

    final copiedMedia = <Map<String, dynamic>>[];
    final retainedPaths = <String>{};
    for (var index = 0; index < mediaPaths.length; index++) {
      final source = File(mediaPaths[index]);
      if (!await source.exists()) continue;
      final prior = previousMedia.whereType<Map>().firstWhere(
        (item) => item['source_path'] == source.path || item['path'] == source.path,
        orElse: () => const <String, dynamic>{},
      );
      final priorPath = prior['path'] as String?;
      final priorFile = priorPath == null ? null : File(priorPath);
      final canReuse = priorFile != null && await priorFile.exists();
      final extension = source.path.contains('.')
          ? source.path.split('.').last.toLowerCase()
          : 'jpg';
      final destination = canReuse
          ? priorFile!
          : File('${mediaDirectory.path}/$index-${DateTime.now().microsecondsSinceEpoch}.$extension');
      if (!canReuse && source.absolute.path != destination.absolute.path) {
        await source.copy(destination.path);
      }
      retainedPaths.add(destination.path);
      copiedMedia.add({
        'path': destination.path,
        'source_path': prior['source_path'] as String? ?? source.path,
        'alt_text': altTexts[mediaPaths[index]] ?? '',
      });
    }

    final now = DateTime.now().toIso8601String();
    final draft = <String, dynamic>{
      'id': id,
      'caption': caption,
      'location': location,
      'media': copiedMedia,
      'updated_at': now,
    };
    drafts.removeWhere((item) => item['id'] == id);
    drafts.insert(0, draft);
    final evicted = drafts.length > _maxDrafts
        ? drafts.skip(_maxDrafts).toList()
        : <Map<String, dynamic>>[];
    if (drafts.length > _maxDrafts) {
      drafts.removeRange(_maxDrafts, drafts.length);
    }
    await _writeDrafts(drafts);
    for (final entity in await mediaDirectory.list().toList()) {
      if (entity is File && !retainedPaths.contains(entity.path)) {
        await entity.delete();
      }
    }
    for (final oldDraft in evicted) {
      final oldId = oldDraft['id'] as String?;
      if (oldId != null) await _deleteMediaDirectory(oldId);
    }
  }

  Future<void> deleteDraft(String id) async {
    final drafts = await getDrafts();
    drafts.removeWhere((draft) => draft['id'] == id);
    await _writeDrafts(drafts);
    await _deleteMediaDirectory(id);
  }
}
