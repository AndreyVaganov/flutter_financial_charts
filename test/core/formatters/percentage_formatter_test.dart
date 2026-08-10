import 'package:flutter_financial_charts/src/core/formatters/percentage_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PercentageFormatter.format', () {
    const formatter = PercentageFormatter();

    test('форматирует положительное значение без знака +', () {
      expect(formatter.format(12.5), '12.50%');
    });

    test('сохраняет минус у отрицательного значения', () {
      expect(formatter.format(-3.2), '-3.20%');
    });

    test('ноль форматируется как 0.00%', () {
      expect(formatter.format(0), '0.00%');
    });

    test('отрицательный ноль печатается без минуса', () {
      expect(formatter.format(-0.0), '0.00%');
    });

    test('значение, округляющееся к нулю, печатается без минуса', () {
      expect(formatter.format(-0.0001), '0.00%');
    });

    test('соблюдает фиксированную точность precision', () {
      const f = PercentageFormatter(precision: 4);
      expect(f.format(1.23456), '1.2346%');
      expect(f.format(-1.23456), '-1.2346%');
    });

    test('точность 0 округляет до целого процента', () {
      const f = PercentageFormatter(precision: 0);
      expect(f.format(12.7), '13%');
      expect(f.format(-12.7), '-13%');
    });

    test('округляет по правилам toStringAsFixed', () {
      expect(formatter.format(2.015), '2.02%');
    });

    test('большое отрицательное значение сохраняет минус', () {
      expect(formatter.format(-1234.5), '-1234.50%');
    });

    test('NaN возвращает пустую строку', () {
      expect(formatter.format(double.nan), '');
    });

    test('Infinity возвращает пустую строку', () {
      expect(formatter.format(double.infinity), '');
      expect(formatter.format(double.negativeInfinity), '');
    });
  });

  group('PercentageFormatter.formatTickmarks', () {
    const formatter = PercentageFormatter();

    test('выводит точность из шага и приписывает %', () {
      final result = formatter.formatTickmarks([0, 0.5, 1.0], 0.5);
      expect(result, ['0.0%', '0.5%', '1.0%']);
    });

    test('целый шаг даёт нулевую точность', () {
      final result = formatter.formatTickmarks([-10, 0, 10, 20], 10);
      expect(result, ['-10%', '0%', '10%', '20%']);
    });

    test('отрицательные деления сохраняют минус', () {
      final result = formatter.formatTickmarks([-2.5, 0, 2.5], 0.5);
      expect(result, ['-2.5%', '0.0%', '2.5%']);
    });

    test('дробный шаг увеличивает точность подписей', () {
      final result = formatter.formatTickmarks([0.25, 0.5], 0.25);
      expect(result, ['0.25%', '0.50%']);
    });

    test('отрицательный ноль в делениях без минуса', () {
      final result = formatter.formatTickmarks([-0.0, 5], 5);
      expect(result, ['0%', '5%']);
    });

    test('пустой список делений даёт пустой результат', () {
      expect(formatter.formatTickmarks([], 1), isEmpty);
    });

    test('невалидное деление заменяется пустой строкой', () {
      final result = formatter.formatTickmarks([double.nan, 5], 5);
      expect(result, ['', '5%']);
    });

    test('Infinity в делениях заменяется пустой строкой', () {
      final result = formatter.formatTickmarks([double.infinity, 5], 5);
      expect(result, ['', '5%']);
    });
  });
}
