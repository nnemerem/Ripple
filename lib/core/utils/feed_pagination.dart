import 'dart:math' as math;

/// A single-based-page request translated to Supabase's zero-based offset and
/// inclusive range. `limit` includes one look-ahead row when the row cap allows
/// it, which lets the caller distinguish a full page from the final page.
class FeedPageRequest {
  const FeedPageRequest._({
    required this.page,
    required this.pageSize,
    required this.offset,
    required this.limit,
  });

  final int page;
  final int pageSize;
  final int offset;
  final int limit;

  /// Inclusive Supabase `.range()` end. Never call this for an empty request.
  int get rangeEnd {
    if (limit <= 0) {
      throw StateError('An empty page request has no Supabase range.');
    }
    return offset + limit - 1;
  }
}

FeedPageRequest feedPageRequest({
  required int page,
  required int pageSize,
  int? maxRows,
}) {
  if (page < 0) throw ArgumentError.value(page, 'page', 'Must be non-negative');
  if (pageSize <= 0) {
    throw ArgumentError.value(pageSize, 'pageSize', 'Must be positive');
  }
  if (maxRows != null && maxRows <= 0) {
    throw ArgumentError.value(maxRows, 'maxRows', 'Must be positive');
  }

  final offset = page * pageSize;
  final remaining = maxRows == null ? null : maxRows - offset;
  final limit = remaining == null
      ? pageSize + 1
      : math.max(0, math.min(pageSize + 1, remaining));
  return FeedPageRequest._(
    page: page,
    pageSize: pageSize,
    offset: offset,
    limit: limit,
  );
}

class FeedPageResult {
  const FeedPageResult({
    required this.rows,
    required this.addedRows,
    required this.hasMore,
    required this.nextPage,
    required this.shouldFetchNext,
  });

  /// The refreshed or accumulated rows to store in screen state.
  final List<Map<String, dynamic>> rows;

  /// Unique, visible rows accepted from this response.
  final List<Map<String, dynamic>> addedRows;
  final bool hasMore;
  final int nextPage;

  /// True when filtering consumed the whole page but another raw page exists.
  final bool shouldFetchNext;
}

/// Applies look-ahead, row caps, hidden IDs, and cross/within-page
/// deduplication in one pure operation shared by feed-like screens.
FeedPageResult evaluateFeedPage({
  required List<Map<String, dynamic>> currentRows,
  required List<Map<String, dynamic>> fetchedRows,
  required FeedPageRequest request,
  required bool refresh,
  Set<String> hiddenIds = const {},
  int? maxRows,
}) {
  final seenIds = refresh
      ? <String>{}
      : currentRows
          .map((row) => row['id'] as String?)
          .whereType<String>()
          .toSet();
  final addedRows = <Map<String, dynamic>>[];

  for (final row in fetchedRows) {
    if (addedRows.length >= request.pageSize) break;
    final id = row['id'] as String?;
    if (hiddenIds.contains(id)) continue;
    if (id != null && !seenIds.add(id)) continue;
    addedRows.add(row);
  }

  final nextOffset = request.offset + request.pageSize;
  final hasMore = request.limit > 0 &&
      fetchedRows.length > request.pageSize &&
      (maxRows == null || nextOffset < maxRows);
  final rows = refresh
      ? List<Map<String, dynamic>>.from(addedRows)
      : (List<Map<String, dynamic>>.from(currentRows)..addAll(addedRows));

  return FeedPageResult(
    rows: rows,
    addedRows: addedRows,
    hasMore: hasMore,
    nextPage: request.limit == 0 ? request.page : request.page + 1,
    shouldFetchNext: addedRows.isEmpty && hasMore,
  );
}
