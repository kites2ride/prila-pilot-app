import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/features/money/domain/earnings_series.dart';

void main() {
  test('quiet days are filled in as zero between from and to', () {
    final s = earningsSeries({
      'from': '2026-11-20',
      'to': '2026-11-26',
      'chart': [
        {'day': '2026-11-21', 'amountPaise': 12000},
        {'day': '2026-11-26', 'amountPaise': 8000},
      ],
    });
    expect(s.length, 7);
    expect(s.first.day, DateTime(2026, 11, 20));
    expect(s.last.day, DateTime(2026, 11, 26));
    expect(s.map((e) => e.paise).toList(), [0, 12000, 0, 0, 0, 0, 8000]);
  });

  test('no from/to: spans the days that have data; nothing at all gives an empty chart', () {
    final s = earningsSeries({
      'chart': [
        {'day': '2026-11-24', 'amountPaise': 100},
        {'day': '2026-11-26', 'amountPaise': 300},
      ],
    });
    expect(s.map((e) => e.paise).toList(), [100, 0, 300]);
    expect(earningsSeries({'chart': []}), isEmpty);
    expect(earningsSeries({}), isEmpty);
  });

  test('a single day (today) has one entry; month ends crossing months still work', () {
    expect(earningsSeries({'from': '2026-11-26', 'to': '2026-11-26', 'chart': []}).length, 1);
    final s = earningsSeries({'from': '2026-10-30', 'to': '2026-11-02', 'chart': []});
    expect(s.map((e) => e.day.day).toList(), [30, 31, 1, 2]);
  });
}
