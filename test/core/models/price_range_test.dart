import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_financial_charts/src/core/models/price_range.dart';

void main() {
  group('PriceRange — базовые геттеры', () {
    test('minValue / maxValue возвращают границы', () {
      const range = PriceRange(10, 20);
      expect(range.minValue, 10);
      expect(range.maxValue, 20);
    });

    test('length == max - min', () {
      const range = PriceRange(10, 25);
      expect(range.length, 15);
    });

    test('length может быть отрицательной при min > max', () {
      const range = PriceRange(20, 10);
      expect(range.length, -10);
    });
  });

  group('PriceRange.isEmpty', () {
    test('false для валидного непустого диапазона', () {
      expect(const PriceRange(10, 20).isEmpty, isFalse);
    });

    test('true при равных границах (нулевая длина)', () {
      expect(const PriceRange(15, 15).isEmpty, isTrue);
    });

    test('true если min == NaN', () {
      expect(PriceRange(double.nan, 20).isEmpty, isTrue);
    });

    test('true если max == NaN', () {
      expect(PriceRange(10, double.nan).isEmpty, isTrue);
    });

    test('true если обе границы NaN', () {
      expect(PriceRange(double.nan, double.nan).isEmpty, isTrue);
    });
  });

  group('PriceRange.merge', () {
    test('с null возвращает исходный диапазон', () {
      const range = PriceRange(10, 20);
      expect(range.merge(null), same(range));
    });

    test('объединяет два пересекающихся диапазона', () {
      final merged = const PriceRange(10, 20).merge(const PriceRange(15, 30));
      expect(merged.minValue, 10);
      expect(merged.maxValue, 30);
    });

    test('объединяет непересекающиеся диапазоны', () {
      final merged = const PriceRange(10, 20).merge(const PriceRange(50, 60));
      expect(merged.minValue, 10);
      expect(merged.maxValue, 60);
    });

    test('вложенный диапазон не меняет границы', () {
      final merged = const PriceRange(0, 100).merge(const PriceRange(40, 60));
      expect(merged.minValue, 0);
      expect(merged.maxValue, 100);
    });

    test('other расширяет обе границы', () {
      final merged = const PriceRange(10, 20).merge(const PriceRange(-5, 35));
      expect(merged.minValue, -5);
      expect(merged.maxValue, 35);
    });
  });

  group('PriceRange.scale', () {
    test('coeff == 1 сохраняет диапазон', () {
      final scaled = const PriceRange(10, 20).scale(1);
      expect(scaled.minValue, 10);
      expect(scaled.maxValue, 20);
    });

    test('coeff == 2 растягивает вокруг центра', () {
      // центр 15, полудлина 5 -> 5*2 = 10 -> [5; 25]
      final scaled = const PriceRange(10, 20).scale(2);
      expect(scaled.minValue, 5);
      expect(scaled.maxValue, 25);
    });

    test('coeff == 0.5 сжимает вокруг центра', () {
      // центр 15, полудлина 5 -> 5*0.5 = 2.5 -> [12.5; 17.5]
      final scaled = const PriceRange(10, 20).scale(0.5);
      expect(scaled.minValue, 12.5);
      expect(scaled.maxValue, 17.5);
    });

    test('coeff == 0 схлопывает в центр', () {
      final scaled = const PriceRange(10, 20).scale(0);
      expect(scaled.minValue, 15);
      expect(scaled.maxValue, 15);
    });
  });

  group('PriceRange.shift', () {
    test('положительный сдвиг двигает обе границы вверх', () {
      final shifted = const PriceRange(10, 20).shift(5);
      expect(shifted.minValue, 15);
      expect(shifted.maxValue, 25);
    });

    test('отрицательный сдвиг двигает обе границы вниз', () {
      final shifted = const PriceRange(10, 20).shift(-10);
      expect(shifted.minValue, 0);
      expect(shifted.maxValue, 10);
    });

    test('нулевой сдвиг не меняет границы', () {
      final shifted = const PriceRange(10, 20).shift(0);
      expect(shifted.minValue, 10);
      expect(shifted.maxValue, 20);
    });

    test('shift сохраняет длину диапазона', () {
      final shifted = const PriceRange(10, 20).shift(7);
      expect(shifted.length, 10);
    });
  });
}
