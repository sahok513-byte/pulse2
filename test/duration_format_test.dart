import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/duration_format.dart';

void main() {
  group('formatDurationRu', () {
    test('returns 0с for zero and negative durations', () {
      expect(formatDurationRu(Duration.zero), '0с');
      expect(formatDurationRu(const Duration(seconds: -5)), '0с');
    });

    test('handles seconds and the minute boundary', () {
      expect(formatDurationRu(const Duration(seconds: 1)), '1с');
      expect(formatDurationRu(const Duration(seconds: 59)), '59с');
      expect(formatDurationRu(const Duration(seconds: 60)), '1мин');
      expect(formatDurationRu(const Duration(seconds: 61)), '1мин 1с');
      expect(formatDurationRu(const Duration(seconds: 90)), '1мин 30с');
      expect(
        formatDurationRu(const Duration(minutes: 59, seconds: 59)),
        '59мин 59с',
      );
    });

    test('formats hours and days', () {
      expect(formatDurationRu(const Duration(hours: 1)), '1ч');
      expect(formatDurationRu(const Duration(hours: 1, minutes: 1)), '1ч 1мин');
      expect(
        formatDurationRu(const Duration(hours: 23, minutes: 59)),
        '23ч 59мин',
      );
      expect(formatDurationRu(const Duration(days: 1)), '1д');
      expect(formatDurationRu(const Duration(days: 1, hours: 2)), '1д 2ч');
      expect(formatDurationRu(const Duration(days: 29)), '29д');
    });

    test('formats months and years', () {
      expect(formatDurationRu(const Duration(days: 30)), '1м');
      expect(formatDurationRu(const Duration(days: 45)), '1м 15д');
      expect(formatDurationRu(const Duration(days: 365)), '1г');
      expect(formatDurationRu(const Duration(days: 400)), '1г 1м 5д');
      expect(formatDurationRu(const Duration(days: 730)), '2г');
    });

    test('formats very large durations', () {
      expect(formatDurationRu(const Duration(days: 10000)), '27г 4м 25д');
      expect(
        formatDurationRu(
          const Duration(days: 10000, hours: 12, minutes: 34, seconds: 56),
        ),
        '27г 4м 25д 12ч 34мин 56с',
      );
    });
  });

  group('formatDurationRu compact', () {
    test('handles zero and seconds', () {
      expect(formatDurationRu(Duration.zero, compact: true), '0с');
      expect(
        formatDurationRu(const Duration(seconds: 59), compact: true),
        '59с',
      );
    });

    test('handles minutes, hours, and days', () {
      expect(formatDurationRu(const Duration(minutes: 1), compact: true), '1м');
      expect(
        formatDurationRu(const Duration(seconds: 90), compact: true),
        '1м 30с',
      );
      expect(
        formatDurationRu(
          const Duration(minutes: 59, seconds: 59),
          compact: true,
        ),
        '59м 59с',
      );
      expect(formatDurationRu(const Duration(hours: 1), compact: true), '1ч');
      expect(
        formatDurationRu(const Duration(hours: 1, minutes: 30), compact: true),
        '1ч 30м',
      );
      expect(formatDurationRu(const Duration(days: 1), compact: true), '1д');
      expect(
        formatDurationRu(const Duration(days: 1, hours: 2), compact: true),
        '1д 2ч',
      );
    });

    test('handles years and months when years are present', () {
      expect(
        formatDurationRu(const Duration(days: 365 + 60), compact: true),
        '1г 2м',
      );
      expect(
        formatDurationRu(const Duration(days: 365 + 5), compact: true),
        '1г 5д',
      );
    });
  });
}
