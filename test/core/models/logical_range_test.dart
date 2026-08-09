import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_financial_charts/src/core/models/logical_range.dart';

void main() {
  group('LogicalRange — геттеры', () {
    test('from / to возвращают границы', () {
      const range = LogicalRange(2.0, 8.0);
      expect(range.from, 2.0);
      expect(range.to, 8.0);
    });

    test('length == to - from + 1 (целые границы)', () {
      // отражает "количество баров" при включительных границах
      expect(const LogicalRange(0, 9).length, 10);
    });

    test('length для дробных границ', () {
      // 8.5 - 2.5 + 1 = 7.0
      expect(const LogicalRange(2.5, 8.5).length, 7.0);
    });

    test('length для вырожденного диапазона from == to равна 1', () {
      expect(const LogicalRange(5, 5).length, 1);
    });
  });

  group('LogicalRange.contains', () {
    const range = LogicalRange(2.0, 8.0);

    test('значение внутри', () {
      expect(range.contains(5.0), isTrue);
    });

    test('нижняя граница включена', () {
      expect(range.contains(2.0), isTrue);
    });

    test('верхняя граница включена', () {
      expect(range.contains(8.0), isTrue);
    });

    test('дробное значение внутри', () {
      expect(range.contains(2.0001), isTrue);
      expect(range.contains(7.9999), isTrue);
    });

    test('ниже нижней границы', () {
      expect(range.contains(1.999), isFalse);
    });

    test('выше верхней границы', () {
      expect(range.contains(8.001), isFalse);
    });

    test('отрицательные логические индексы (бары левее данных)', () {
      const negRange = LogicalRange(-5.0, -1.0);
      expect(negRange.contains(-3.0), isTrue);
      expect(negRange.contains(-5.0), isTrue);
      expect(negRange.contains(-1.0), isTrue);
      expect(negRange.contains(0.0), isFalse);
      expect(negRange.contains(-6.0), isFalse);
    });
  });
}
