import 'package:flutter_test/flutter_test.dart';
import 'package:medicare_app/core/api/paged.dart';

void main() {
  test('parses a page and maps each item', () {
    final page = Paged.fromJson({
      'content': [
        {'id': 1},
        {'id': 2},
      ],
      'page': 0,
      'size': 10,
      'totalElements': 12,
      'totalPages': 2,
    }, (json) => json['id'] as int);

    expect(page.content, [1, 2]);
    expect(page.hasMore, isTrue);
  });
}
