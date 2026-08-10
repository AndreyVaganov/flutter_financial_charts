import 'package:flutter_financial_charts/src/core/formatters/volume_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('VolumeFormatter.format', () {
    group('значения меньше 1000 (без суффикса)', () {
      const formatter = VolumeFormatter();

      test('ноль', () {
        expect(formatter.format(0), '0');
      });

      test('малое целое', () {
        expect(formatter.format(1), '1');
        expect(formatter.format(42), '42');
        expect(formatter.format(999), '999');
      });

      test('дробное при precision=0 округляется', () {
        expect(formatter.format(12.4), '12');
        expect(formatter.format(12.6), '13');
      });
    });

    group('тысячи (K)', () {
      const formatter = VolumeFormatter();

      test('ровная тысяча', () {
        expect(formatter.format(1000), '1K');
      });

      test('граница 1000', () {
        expect(formatter.format(1500), '2K'); // precision=0 => округление
        expect(formatter.format(9999), '10K');
      });

      test('верхняя граница диапазона K', () {
        expect(formatter.format(999000), '999K');
      });
    });

    group('миллионы (M)', () {
      const formatter = VolumeFormatter();

      test('ровный миллион', () {
        expect(formatter.format(1000000), '1M');
      });

      test('в середине диапазона', () {
        expect(formatter.format(2500000), '3M'); // precision=0
        expect(formatter.format(999000000), '999M');
      });
    });

    group('миллиарды (B)', () {
      const formatter = VolumeFormatter();

      test('ровный миллиард', () {
        expect(formatter.format(1000000000), '1B');
      });

      test('большое значение', () {
        expect(formatter.format(12300000000), '12B');
      });
    });

    group('precision > 0', () {
      const formatter = VolumeFormatter(precision: 1);

      test('дробная тысяча', () {
        expect(formatter.format(1500), '1.5K');
      });

      test('дробный миллион', () {
        expect(formatter.format(1230000), '1.2M');
      });

      test('дробный миллиард', () {
        expect(formatter.format(1250000000), '1.3B'); // округление до 1 знака
      });

      test('целое значение печатается без хвостового .0', () {
        expect(formatter.format(1000), '1K');
      });
    });

    group('обрезка незначащих нулей', () {
      const formatter = VolumeFormatter(precision: 2);

      test('хвостовые нули убираются', () {
        expect(formatter.format(1500), '1.5K'); // 1.50K -> 1.5K
      });

      test('полностью нулевая дробь убирается вместе с точкой', () {
        expect(formatter.format(2000000), '2M'); // 2.00M -> 2M
      });
    });

    group('отрицательные значения', () {
      const formatter = VolumeFormatter(precision: 1);

      test('сохраняют знак', () {
        expect(formatter.format(-1500), '-1.5K');
        expect(formatter.format(-2000000), '-2M');
      });

      test('малое отрицательное без суффикса', () {
        expect(VolumeFormatter().format(-42), '-42');
      });

      test('отрицательный ноль печатается без минуса', () {
        expect(VolumeFormatter().format(-0.0), '0');
      });
    });

    group('невалидные значения', () {
      const formatter = VolumeFormatter();

      test('NaN -> пустая строка', () {
        expect(formatter.format(double.nan), '');
      });

      test('+Infinity -> пустая строка', () {
        expect(formatter.format(double.infinity), '');
      });

      test('-Infinity -> пустая строка', () {
        expect(formatter.format(double.negativeInfinity), '');
      });
    });
  });

  group('VolumeFormatter.formatTickmarks', () {
    const formatter = VolumeFormatter();

    test('пустой список', () {
      expect(formatter.formatTickmarks([], 1000), <String>[]);
    });

    test('форматирует каждый элемент независимо', () {
      final result = formatter.formatTickmarks([
        0,
        1000,
        1000000,
        1000000000,
      ], 1000);
      expect(result, ['0', '1K', '1M', '1B']);
    });

    test('невалидные элементы дают пустые строки, не роняя список', () {
      final result = formatter.formatTickmarks([
        1000,
        double.nan,
        2000000,
      ], 1000);
      expect(result, ['1K', '', '2M']);
    });

    test('step не влияет на компактную запись объёма', () {
      final a = formatter.formatTickmarks([1500000], 1);
      final b = formatter.formatTickmarks([1500000], 500000);
      expect(a, b);
    });

    test('precision применяется к делениям', () {
      const p1 = VolumeFormatter(precision: 1);
      expect(p1.formatTickmarks([1500, 2500000], 500), ['1.5K', '2.5M']);
    });
  });
}
