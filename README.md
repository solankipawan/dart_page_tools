# dart_page_tools

Convert page selections from a print dialog into list indices, plan batches,
or restore reading order after scanning a stack twice. Works in Dart and
Flutter with no runtime dependencies. All operations use integers and text.
Your application handles file access, rendering and PDF output.

## Install

```sh
dart pub add dart_page_tools
```

## Select pages

Page numbers in text start at **1**. List indices start at **0**.

```dart
import 'package:dart_page_tools/dart_page_tools.dart';

void main() {
  final pages = parsePageRanges('9-, 1-3, 7, 2', 10);
  print(pages); // [0, 1, 2, 6, 8, 9]
  print(formatPageRanges(pages)); // 1-3, 7, 9-10
  print(oddPositions(5)); // [0, 2, 4]
  print(evenPositions(5)); // [1, 3]
  print(chunkPages(5, 2)); // [[0, 1], [2, 3], [4]]
}
```

Ranges include both endpoints. Use `-3` for the first three pages or `9-`
for page nine through the end. Hyphens and en dashes work. Both parsing
and formatting sort selections and remove duplicates. Blank input selects
nothing. Malformed, descending or out-of-bounds ranges throw
`FormatException`. Negative counts or indices and batch sizes below one
throw `RangeError`. Results are materialized in memory, so use the actual
document length for the page count.

## Reorder a two-pass scan

Scan all fronts first, then all backs. By default the last sheet comes
first on the return pass. Set `backsReversed: false` when both passes
start with the same sheet. For an odd page count the last sheet has no back.

```dart
const scans = ['front A', 'front B', 'back B', 'back A'];
final order = interleaveOrder(scans.length);
final pages = [for (final i in order) scans[i]];
// [front A, back A, front B, back B]
```

## Development

Run `dart pub get`, `dart analyze` and `dart test` from the repository root.
Try the runnable example with `dart run example/main.dart`.

## License

[MIT](LICENSE)
