import 'package:flutter_financial_charts/src/core/formatters/precision_from_step.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PrecisionFromStep', () {
    const sut = PrecisionFromStep();

    group('целые шаги дают нулевую точность', () {
      final cases = <double, int>{1: 0, 2: 0, 5: 0, 10: 0, 100: 0, 1000: 0};

      cases.forEach((step, expected) {
        test('of($step) == $expected', () {
          expect(sut.of(step), expected);
        });
      });
    });

    group(
      'дробные шаги выводят точность из числа значащих десятичных знаков',
      () {
        final cases = <double, int>{
          0.5: 1,
          0.25: 2,
          0.1: 1,
          0.01: 2,
          0.001: 3,
          0.0001: 4,
          0.125: 3,
          0.05: 2,
          0.005: 3,
        };

        cases.forEach((step, expected) {
          test('of($step) == $expected', () {
            expect(sut.of(step), expected);
          });
        });
      },
    );

    group('нецелые шаги > 1 дают нулевую точность (целая часть значима)', () {
      // Деления кратны шагу; для шагов >= 1 достаточно целых подписей.
      final cases = <double, int>{1.5: 0, 2.5: 0, 12.5: 0};

      cases.forEach((step, expected) {
        test('of($step) == $expected', () {
          expect(sut.of(step), expected);
        });
      });
    });

    group('ограничение maxPrecision', () {
      test('очень мелкий шаг обрезается до maxPrecision по умолчанию (8)', () {
        expect(sut.of(0.0000000001), 8);
      });

      test('уважается пользовательский maxPrecision', () {
        const limited = PrecisionFromStep(maxPrecision: 3);
        expect(limited.of(0.00001), 3);
      });

      test('точность в пределах лимита не обрезается', () {
        const limited = PrecisionFromStep(maxPrecision: 4);
        expect(limited.of(0.001), 3);
      });
    });

    group('вырожденные и невалидные шаги дают 0 (безопасное значение)', () {
      final cases = <String, double>{
        'ноль': 0,
        'отрицательный целый': -1,
        'отрицательный дробный': -0.25,
        'NaN': double.nan,
        'infinity': double.infinity,
        'negative infinity': double.negativeInfinity,
      };

      cases.forEach((name, step) {
        test('of($name) == 0', () {
          expect(sut.of(step), 0);
        });
      });
    });

    group('устойчивость к погрешности double', () {
      test('0.1 + 0.2 (≈0.30000000000000004) трактуется как 1 знак', () {
        expect(sut.of(0.1 + 0.2), 1);
      });

      test('шаг, близкий к целому из-за погрешности, даёт 0', () {
        expect(sut.of(0.9999999999999998), 0);
      });
    });
  });
}
