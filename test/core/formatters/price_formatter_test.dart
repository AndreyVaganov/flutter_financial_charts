// test/core/formatters/price_formatter_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_financial_charts/src/core/formatters/price_formatter.dart';

void main() {
  group('PriceFormatter.format', () {
    group('фиксированная точность precision', () {
      test('форматирует с точностью по умолчанию (2)', () {
        const formatter = PriceFormatter();
        expect(formatter.format(123.456), '123.46');
      });

      test('дополняет нулями до precision', () {
        const formatter = PriceFormatter();
        expect(formatter.format(123), '123.00');
        expect(formatter.format(123.4), '123.40');
      });

      test('precision = 0 — целочисленный вывод', () {
        const formatter = PriceFormatter(precision: 0, minMove: 1);
        expect(formatter.format(123.4), '123');
        expect(formatter.format(123.6), '124');
      });

      test('высокая precision (крипта)', () {
        const formatter = PriceFormatter(precision: 8, minMove: 0.00000001);
        expect(formatter.format(0.00012345), '0.00012345');
      });
    });

    group('округление', () {
      test('банковское/математическое округление вверх', () {
        const formatter = PriceFormatter();
        expect(formatter.format(1.005), '1.01'); // ⚠️ см. примечание про double
      });

      test('округление вниз', () {
        const formatter = PriceFormatter();
        expect(formatter.format(1.004), '1.00');
      });
    });

    group('привязка к minMove', () {
      // ⚠️ Требует подтверждения: округляет ли format() к сетке minMove?
      test('minMove = 0.25 привязывает к четверти', () {
        const formatter = PriceFormatter(precision: 2, minMove: 0.25);
        expect(formatter.format(1.10), '1.00'); // ближайшая четверть — 1.00
        expect(formatter.format(1.13), '1.25'); // ближайшая четверть — 1.25
        expect(formatter.format(1.37), '1.25');
        expect(formatter.format(1.38), '1.50');
      });

      test('minMove = 0.5 привязывает к половине', () {
        const formatter = PriceFormatter(precision: 1, minMove: 0.5);
        expect(formatter.format(1.24), '1.0');
        expect(formatter.format(1.25), '1.5');
        expect(formatter.format(1.74), '1.5');
        expect(formatter.format(1.75), '2.0');
      });
    });

    group('знак и ноль', () {
      test('отрицательные значения', () {
        const formatter = PriceFormatter();
        expect(formatter.format(-123.456), '-123.46');
      });

      test('ноль', () {
        const formatter = PriceFormatter();
        expect(formatter.format(0), '0.00');
      });

      test('очень малое отрицательное не даёт "-0.00"', () {
        // ⚠️ Требует подтверждения политики знака нуля.
        const formatter = PriceFormatter();
        expect(formatter.format(-0.0001), '0.00');
      });
    });

    group('невалидные значения', () {
      // ⚠️ Требует подтверждения: throw / '' / 'NaN' / '—' ?
      test('NaN', () {
        const formatter = PriceFormatter();
        expect(() => formatter.format(double.nan), throwsArgumentError);
      });

      test('Infinity', () {
        const formatter = PriceFormatter();
        expect(() => formatter.format(double.infinity), throwsArgumentError);
      });
    });
  });

  group('PriceFormatter.formatTickmarks', () {
    test('точность выводится из шага, а не из precision', () {
      // precision=2, но шаг 0.001 => 3 знака у делений
      const formatter = PriceFormatter(precision: 2);
      final result = formatter.formatTickmarks([1.001, 1.002, 1.003], 0.001);
      expect(result, ['1.001', '1.002', '1.003']);
    });

    test('целочисленный шаг (>=1) => 0 знаков', () {
      const formatter = PriceFormatter(precision: 2);
      final result = formatter.formatTickmarks([100, 200, 300], 100);
      expect(result, ['100', '200', '300']);
    });

    test('шаг 0.5 => 1 знак', () {
      const formatter = PriceFormatter();
      final result = formatter.formatTickmarks([1.0, 1.5, 2.0], 0.5);
      expect(result, ['1.0', '1.5', '2.0']);
    });

    test('пустой список делений', () {
      const formatter = PriceFormatter();
      expect(formatter.formatTickmarks([], 0.5), isEmpty);
    });

    test('сохраняет порядок и количество элементов', () {
      const formatter = PriceFormatter();
      final input = [3.14, 2.71, 1.41];
      final result = formatter.formatTickmarks(input, 0.01);
      expect(result, hasLength(input.length));
      expect(result, ['3.14', '2.71', '1.41']);
    });

    test('отрицательные деления', () {
      const formatter = PriceFormatter();
      final result = formatter.formatTickmarks([-1.5, 0.0, 1.5], 0.5);
      expect(result, ['-1.5', '0.0', '1.5']);
    });

    test('вырожденный шаг (0) => 0 знаков (безопасное поведение)', () {
      // Согласовано с PrecisionFromStep: step<=0 => 0
      const formatter = PriceFormatter();
      final result = formatter.formatTickmarks([1.0, 2.0], 0);
      expect(result, ['1', '2']);
    });
  });
}
