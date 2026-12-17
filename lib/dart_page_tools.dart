/// Page selection and ordering for in-memory lists of pages.
///
/// Text uses one-based page numbers. All returned indices are zero-based.
library;

final _number = RegExp(r'^[0-9]+$');
final _range = RegExp(r'^([0-9]*)\s*[-–]\s*([0-9]*)$');

/// Parses comma-separated page numbers and inclusive ranges.
///
/// With 8 pages, `-2, 5, 7-` selects indices `[0, 1, 4, 6, 7]`.
/// The result is sorted and unique. Blank input selects no pages.
/// Throws [FormatException] for malformed or out-of-bounds selections,
/// or [RangeError] for a negative [pageCount].
List<int> parsePageRanges(String input, int pageCount) {
  RangeError.checkNotNegative(pageCount, 'pageCount');
  if (input.trim().isEmpty) return [];
  final indices = <int>{};
  for (final token in input.split(',')) {
    final part = token.trim();
    final match = _range.firstMatch(part);
    int page(String value) {
      final n = int.tryParse(value, radix: 10);
      if (n == null || n < 1 || n > pageCount) {
        throw FormatException('Page outside 1–$pageCount', part);
      }
      return n;
    }

    if (_number.hasMatch(part)) {
      indices.add(page(part) - 1);
    } else if (match != null &&
        (match[1]!.isNotEmpty || match[2]!.isNotEmpty)) {
      final first = match[1]!.isEmpty ? 1 : page(match[1]!);
      final last = match[2]!.isEmpty ? pageCount : page(match[2]!);
      if (first > last) throw FormatException('Descending range', part);
      for (var i = first - 1; i < last; i++) {
        indices.add(i);
      }
    } else {
      throw FormatException('Expected a page or range', part);
    }
  }
  return indices.toList()..sort();
}

/// Compacts zero-based [indices] into sorted one-based text such as `1-3, 7`.
/// Duplicate indices are ignored. Negative indices throw [RangeError].
String formatPageRanges(Iterable<int> indices) {
  final sorted = indices.toSet().toList()..sort();
  if (sorted.isEmpty) return '';
  RangeError.checkNotNegative(sorted.first, 'index');
  final parts = <String>[];
  var start = sorted.first;
  var end = start;
  void flush() {
    parts.add(start == end ? '${start + 1}' : '${start + 1}-${end + 1}');
  }

  for (final i in sorted.skip(1)) {
    if (i != end + 1) {
      flush();
      start = i;
    }
    end = i;
  }
  flush();
  return parts.join(', ');
}

/// Groups [count] page indices into batches of at most [every] pages.
/// Throws [RangeError] for negative counts or a nonpositive batch size.
List<List<int>> chunkPages(int count, int every) {
  RangeError.checkNotNegative(count, 'count');
  if (every < 1) throw RangeError.range(every, 1, null, 'every');
  final groups = <List<int>>[];
  for (var i = 0; i < count; i++) {
    if (i % every == 0) groups.add([]);
    groups.last.add(i);
  }
  return groups;
}

/// Returns the positions of odd-numbered pages (1, 3, 5, ...).
List<int> oddPositions(int count) {
  RangeError.checkNotNegative(count, 'count');
  return [for (var i = 0; i < count; i += 2) i];
}

/// Returns the positions of even-numbered pages (2, 4, 6, ...).
List<int> evenPositions(int count) {
  RangeError.checkNotNegative(count, 'count');
  return [for (var i = 1; i < count; i += 2) i];
}

/// Restores reading order when all fronts were scanned before all backs.
///
/// Set [backsReversed] to false if the backs were scanned first sheet first.
/// An odd [count] means the final sheet has only a front.
List<int> interleaveOrder(int count, {bool backsReversed = true}) {
  RangeError.checkNotNegative(count, 'count');
  final backs = count ~/ 2;
  final fronts = count - backs;
  return [
    for (var i = 0; i < fronts; i++) ...[
      i,
      if (i < backs) backsReversed ? count - 1 - i : fronts + i,
    ],
  ];
}
