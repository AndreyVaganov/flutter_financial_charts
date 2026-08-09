import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_financial_charts/src/core/models/int_range_predicate.dart';
import 'package:flutter_financial_charts/src/core/models/range.dart';

void main() {
  const predicate = IntRangePredicate();

  group('IntRangePredicate.contains', () {
    test('индекс внутри диапазона', () {
      expect(predicate.contains(const Range(0, 10), 5), isTrue);
    });

    test('нижняя граница включена', () {
      expect(predicate.contains(const Range(0, 10), 0), isTrue);
    });

    test('верхняя граница включена', () {
      expect(predicate.contains(const Range(0, 10), 10), isTrue);
    });

    test('индекс ниже диапазона', () {
      expect(predicate.contains(const Range(0, 10), -1), isFalse);
    });

    test('индекс выше диапазона', () {
      expect(predicate.contains(const Range(0, 10), 11), isFalse);
    });

    test('вырожденный диапазон [5;5] содержит только 5', () {
      const range = Range(5, 5);
      expect(predicate.contains(range, 5), isTrue);
      expect(predicate.contains(range, 4), isFalse);
      expect(predicate.contains(range, 6), isFalse);
    });

    test('диапазон с отрицательными границами', () {
      const range = Range(-10, -5);
      expect(predicate.contains(range, -7), isTrue);
      expect(predicate.contains(range, -10), isTrue);
      expect(predicate.contains(range, -5), isTrue);
      expect(predicate.contains(range, -4), isFalse);
      expect(predicate.contains(range, -11), isFalse);
    });

    test('инвертированный диапазон [10;0] не содержит ничего', () {
      // from > to -> условие index>=from && index<=to невыполнимо
      const range = Range(10, 0);
      expect(predicate.contains(range, 5), isFalse);
      expect(predicate.contains(range, 0), isFalse);
      expect(predicate.contains(range, 10), isFalse);
    });
  });
}
