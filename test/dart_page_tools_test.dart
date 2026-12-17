import 'package:dart_page_tools/dart_page_tools.dart';
import 'package:test/test.dart';

void main() {
  test('accepts whitespace, open ends, overlap and en dashes', () {
    expect(parsePageRanges(' 9- , -2, 2 – 4, 4, 9 ', 10), [0, 1, 2, 3, 8, 9]);
    expect(parsePageRanges('  ', 0), isEmpty);
    expect(parsePageRanges('1-1', 1), [0]);
  });
  test('rejects invalid input', () {
    for (final s in [
      '0',
      '6',
      '4-2',
      '-',
      'a',
      '1,,2',
      '-6',
      '0x2',
      '1-2-3',
      '2,',
      '+1',
      '99999999999999999999999'
    ]) {
      expect(() => parsePageRanges(s, 5), throwsFormatException, reason: s);
    }
    expect(() => parsePageRanges('1', 0), throwsFormatException);
  });
  test('formats without mutating input', () {
    final input = [6, 1, 2, 0, 1];
    expect(formatPageRanges(input), '1-3, 7');
    expect(input, [6, 1, 2, 0, 1]);
    expect(formatPageRanges([]), '');
  });
  test('round trips every subset of eight pages', () {
    for (var mask = 0; mask < 256; mask++) {
      final pages = [
        for (var i = 0; i < 8; i++)
          if (mask & (1 << i) != 0) i
      ];
      expect(parsePageRanges(formatPageRanges(pages.reversed), 8), pages);
    }
  });
  test('chunks keep final partial group', () {
    expect(chunkPages(5, 2), [
      [0, 1],
      [2, 3],
      [4]
    ]);
    expect(chunkPages(0, 1), isEmpty);
    expect(chunkPages(2, 3), [
      [0, 1]
    ]);
  });
  test('rejects invalid sizes and indices', () {
    for (final f in [
      () => chunkPages(2, 0),
      () => chunkPages(2, -1),
      () => chunkPages(-1, 1),
      () => parsePageRanges('', -1),
      () => formatPageRanges([-1]),
      () => interleaveOrder(-1),
      () => oddPositions(-1),
      () => evenPositions(-1)
    ]) {
      expect(f, throwsRangeError);
    }
  });
  test('odd and even refer to printed page numbers', () {
    expect(oddPositions(5), [0, 2, 4]);
    expect(evenPositions(5), [1, 3]);
  });
  test('restores both scan directions with or without a final back', () {
    for (var count = 0; count <= 100; count++) {
      for (final reverse in [true, false]) {
        final backs = evenPositions(count);
        final scans = [
          ...oddPositions(count),
          ...reverse ? backs.reversed : backs
        ];
        final order = interleaveOrder(count, backsReversed: reverse);
        expect(order.map((i) => scans[i]), List.generate(count, (i) => i));
      }
    }
  });
}
