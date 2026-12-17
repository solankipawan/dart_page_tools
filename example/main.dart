import 'package:dart_page_tools/dart_page_tools.dart';

void main() {
  final selected = parsePageRanges('1-3, 7, 9-', 10);
  print(selected); // [0, 1, 2, 6, 8, 9]
  print(formatPageRanges(selected)); // 1-3, 7, 9-10
  print(chunkPages(5, 2)); // [[0, 1], [2, 3], [4]]

  const scans = ['front A', 'front B', 'back B', 'back A'];
  final order = interleaveOrder(scans.length);
  print([for (final i in order) scans[i]]);
  // [front A, back A, front B, back B]
}
