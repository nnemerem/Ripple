import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/core/utils/feed_pagination.dart';

List<Map<String, dynamic>> rowsBetween(int start, int count) =>
    List.generate(count, (index) => {'id': '${start + index}'});

void main() {
  group('feedPageRequest', () {
    test('uses an inclusive Supabase range with one look-ahead row', () {
      final first = feedPageRequest(page: 0, pageSize: 10);
      expect(first.offset, 0);
      expect(first.limit, 11);
      expect(first.rangeEnd, 10);

      final second = feedPageRequest(page: 1, pageSize: 10);
      expect(second.offset, 10);
      expect(second.limit, 11);
      expect(second.rangeEnd, 20);
    });

    test('shortens the final capped request instead of crossing 10,000 rows', () {
      final penultimate = feedPageRequest(
        page: 998,
        pageSize: 10,
        maxRows: 10000,
      );
      expect(penultimate.offset, 9980);
      expect(penultimate.limit, 11);

      final last = feedPageRequest(page: 999, pageSize: 10, maxRows: 10000);
      expect(last.offset, 9990);
      expect(last.limit, 10);
      expect(last.rangeEnd, 9999);

      final beyond = feedPageRequest(page: 1000, pageSize: 10, maxRows: 10000);
      expect(beyond.offset, 10000);
      expect(beyond.limit, 0);
      expect(() => beyond.rangeEnd, throwsStateError);
    });

    test('also caps Explore twenty-row pages at the same boundary', () {
      final last = feedPageRequest(page: 499, pageSize: 20, maxRows: 10000);
      expect(last.offset, 9980);
      expect(last.limit, 20);
      expect(last.rangeEnd, 9999);
      expect(
        feedPageRequest(page: 500, pageSize: 20, maxRows: 10000).limit,
        0,
      );
    });

    test('rejects invalid pagination inputs', () {
      expect(() => feedPageRequest(page: -1, pageSize: 10), throwsArgumentError);
      expect(() => feedPageRequest(page: 0, pageSize: 0), throwsArgumentError);
      expect(
        () => feedPageRequest(page: 0, pageSize: 10, maxRows: 0),
        throwsArgumentError,
      );
    });
  });

  group('evaluateFeedPage', () {
    test('accepts a full page and reports look-ahead availability', () {
      final request = feedPageRequest(page: 0, pageSize: 10);
      final result = evaluateFeedPage(
        currentRows: const [],
        fetchedRows: rowsBetween(0, 11),
        request: request,
        refresh: true,
      );
      expect(result.rows.map((row) => row['id']), rowsBetween(0, 10).map((row) => row['id']));
      expect(result.addedRows, hasLength(10));
      expect(result.hasMore, isTrue);
      expect(result.nextPage, 1);
      expect(result.shouldFetchNext, isFalse);
    });

    test('deduplicates within the response and against existing rows', () {
      final request = feedPageRequest(page: 1, pageSize: 3);
      final result = evaluateFeedPage(
        currentRows: rowsBetween(0, 3),
        fetchedRows: [
          {'id': '2'},
          {'id': '3'},
          {'id': '3'},
          {'id': '4'},
          {'id': '5'},
        ],
        request: request,
        refresh: false,
      );
      expect(result.addedRows.map((row) => row['id']), ['3', '4', '5']);
      expect(result.rows.map((row) => row['id']), ['0', '1', '2', '3', '4', '5']);
    });

    test('uses look-ahead rows to backfill filtered duplicates', () {
      final request = feedPageRequest(page: 0, pageSize: 2);
      final result = evaluateFeedPage(
        currentRows: rowsBetween(0, 2),
        fetchedRows: [
          {'id': '0'},
          {'id': '1'},
          {'id': '2'},
        ],
        request: request,
        refresh: false,
      );
      expect(result.addedRows.map((row) => row['id']), ['2']);
      expect(result.shouldFetchNext, isFalse);
    });

    test('requests another page when filtering consumes a nonfinal page', () {
      final request = feedPageRequest(page: 0, pageSize: 2);
      final result = evaluateFeedPage(
        currentRows: rowsBetween(0, 2),
        fetchedRows: [
          {'id': '0'},
          {'id': '1'},
          {'id': '0'},
        ],
        request: request,
        refresh: false,
        hiddenIds: const {'1'},
      );
      expect(result.addedRows, isEmpty);
      expect(result.rows, hasLength(2));
      expect(result.hasMore, isTrue);
      expect(result.shouldFetchNext, isTrue);
      expect(result.nextPage, 1);
    });

    test('refresh replaces rather than appends old state', () {
      final request = feedPageRequest(page: 0, pageSize: 2);
      final result = evaluateFeedPage(
        currentRows: rowsBetween(50, 2),
        fetchedRows: rowsBetween(0, 2),
        request: request,
        refresh: true,
      );
      expect(result.rows.map((row) => row['id']), ['0', '1']);
    });

    test('an empty capped request neither advances nor fetches recursively', () {
      final request = feedPageRequest(page: 1000, pageSize: 10, maxRows: 10000);
      final result = evaluateFeedPage(
        currentRows: rowsBetween(9990, 10),
        fetchedRows: const [],
        request: request,
        refresh: false,
        maxRows: 10000,
      );
      expect(result.hasMore, isFalse);
      expect(result.shouldFetchNext, isFalse);
      expect(result.nextPage, 1000);
      expect(result.rows, hasLength(10));
    });
  });

  test('Home pagination stops at exactly 10,000 unique rows', () {
    var page = 0;
    var requestCount = 0;
    var current = <Map<String, dynamic>>[];
    var hasMore = true;

    while (hasMore) {
      final request = feedPageRequest(page: page, pageSize: 10, maxRows: 10000);
      expect(request.limit, greaterThan(0));
      requestCount++;
      final result = evaluateFeedPage(
        currentRows: current,
        fetchedRows: rowsBetween(request.offset, request.limit),
        request: request,
        refresh: false,
        maxRows: 10000,
      );
      current = result.rows;
      hasMore = result.hasMore;
      page = result.nextPage;
      expect(requestCount, lessThanOrEqualTo(1000));
    }

    expect(requestCount, 1000);
    expect(current, hasLength(10000));
    expect(current.first['id'], '0');
    expect(current.last['id'], '9999');
    expect(page, 1000);
  });
}
