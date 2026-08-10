import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_financial_charts/src/core/models/price_range.dart';
import 'package:flutter_financial_charts/src/core/models/range.dart';
import 'package:flutter_financial_charts/src/scales/price_scale/i_price_range_source.dart';
import 'package:flutter_financial_charts/src/scales/price_scale/price_range_calculator.dart';

class _MockPriceRangeSource extends Mock implements IPriceRangeSource {}

void main() {
  const calculator = PriceRangeCalculator();

  late Range<int> visibleRange;

  setUp(() {
    visibleRange = const Range<int>(0, 10);
  });

  // Хелпер: источник, всегда отдающий заданный диапазон.
  IPriceRangeSource sourceOf(IPriceRange? range) {
    final source = _MockPriceRangeSource();
    when(() => source.priceRangeForRange(any())).thenReturn(range);
    return source;
  }

  // Удобное сравнение диапазонов по значениям.
  void expectRange(IPriceRange? actual, double min, double max) {
    expect(actual, isNotNull);
    expect(actual!.minValue, min);
    expect(actual.maxValue, max);
  }

  group('PriceRangeCalculator.calculate', () {
    group('когда источников нет / все пустые', () {
      test('пустой список источников -> null', () {
        final result = calculator.calculate(const [], visibleRange);
        expect(result, isNull);
      });

      test('единственный источник вернул null -> null', () {
        final result = calculator.calculate([sourceOf(null)], visibleRange);
        expect(result, isNull);
      });

      test('все источники вернули null -> null', () {
        final result = calculator.calculate([
          sourceOf(null),
          sourceOf(null),
          sourceOf(null),
        ], visibleRange);
        expect(result, isNull);
      });
    });

    group('единственный источник', () {
      test('возвращает его диапазон без изменений', () {
        final result = calculator.calculate([
          sourceOf(const PriceRange(10, 20)),
        ], visibleRange);
        expectRange(result, 10, 20);
      });
    });

    group('несколько источников', () {
      test('объединяет диапазоны в общий (min из min, max из max)', () {
        final result = calculator.calculate([
          sourceOf(const PriceRange(10, 20)),
          sourceOf(const PriceRange(5, 15)),
          sourceOf(const PriceRange(12, 30)),
        ], visibleRange);
        expectRange(result, 5, 30);
      });

      test('null-источники игнорируются при объединении', () {
        final result = calculator.calculate([
          sourceOf(null),
          sourceOf(const PriceRange(8, 12)),
          sourceOf(null),
          sourceOf(const PriceRange(3, 9)),
        ], visibleRange);
        expectRange(result, 3, 12);
      });

      test('вложенные диапазоны — берётся внешний', () {
        final result = calculator.calculate([
          sourceOf(const PriceRange(0, 100)),
          sourceOf(const PriceRange(40, 60)),
        ], visibleRange);
        expectRange(result, 0, 100);
      });

      test('идентичные диапазоны -> тот же диапазон', () {
        final result = calculator.calculate([
          sourceOf(const PriceRange(10, 20)),
          sourceOf(const PriceRange(10, 20)),
        ], visibleRange);
        expectRange(result, 10, 20);
      });

      test('отрицательные значения обрабатываются корректно', () {
        final result = calculator.calculate([
          sourceOf(const PriceRange(-50, -10)),
          sourceOf(const PriceRange(-30, 5)),
        ], visibleRange);
        expectRange(result, -50, 5);
      });
    });

    group('вырожденный диапазон (min == max)', () {
      test('один источник с нулевой длиной', () {
        final result = calculator.calculate([
          sourceOf(const PriceRange(42, 42)),
        ], visibleRange);
        expectRange(result, 42, 42);
      });

      test('нулевой диапазон расширяется соседним', () {
        final result = calculator.calculate([
          sourceOf(const PriceRange(42, 42)),
          sourceOf(const PriceRange(40, 45)),
        ], visibleRange);
        expectRange(result, 40, 45);
      });
    });

    group('делегирование в источники', () {
      test('каждому источнику передаётся тот же visibleRange', () {
        final s1 = sourceOf(const PriceRange(1, 2));
        final s2 = sourceOf(const PriceRange(3, 4));

        calculator.calculate([s1, s2], visibleRange);

        verify(() => s1.priceRangeForRange(visibleRange)).called(1);
        verify(() => s2.priceRangeForRange(visibleRange)).called(1);
      });

      test('visibleRange == null пробрасывается в источники', () {
        final source = _MockPriceRangeSource();
        when(
          () => source.priceRangeForRange(null),
        ).thenReturn(const PriceRange(1, 5));

        final result = calculator.calculate([source], null);

        expectRange(result, 1, 5);
        verify(() => source.priceRangeForRange(null)).called(1);
      });
    });
  });
}
