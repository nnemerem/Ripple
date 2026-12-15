import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/core/utils/comment_filter.dart';

void main() {
  final comments = <Map<String, dynamic>>[
    {
      'content': 'Lovely colors in this photo',
      'profiles': {'display_name': 'Amina Yusuf', 'username': 'amina'},
    },
    {
      'content': 'Thanks for sharing',
      'profiles': {'username': 'tunde'},
    },
  ];

  test('filters case-insensitively by comment text and author fields', () {
    expect(filterComments(comments, query: 'LOVELY').single['content'],
        'Lovely colors in this photo');
    expect(filterComments(comments, query: 'amina').single['content'],
        'Lovely colors in this photo');
    expect(filterComments(comments, query: 'yusuf').single['content'],
        'Lovely colors in this photo');
  });

  test('empty query preserves order and unmatched query returns empty', () {
    expect(filterComments(comments, query: ' ').map((c) => c['content']),
        comments.map((c) => c['content']));
    expect(filterComments(comments, query: 'missing'), isEmpty);
  });
}
