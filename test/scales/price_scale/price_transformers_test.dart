import 'dart:math' as math;

import 'package:flutter_financial_charts/src/core/models/bar_price.dart';
import 'package:flutter_financial_charts/src/core/enums/price_scale_mode.dart';
import 'package:flutter_financial_charts/src/scales/price_scale/transformers/i_price_transformer.dart';
import 'package:flutter_financial_charts/src/scales/price_scale/transformers/normal_price_transformer.dart';
import 'package:flutter_financial_charts/src/scales/price_scale/transformers/logarithmic_price_transformer.dart';
import 'package:flutter_financial_charts/src/scales/price_scale/transformers/percentage_price_transformer.dart';
import 'package:flutter_financial_charts/src/scales/price_scale/transformers/indexed_to_100_price_transformer.dart';
import 'package:flutter_financial_charts/src/scales/price_scale/transformers/price_transformer_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

/// Опорный бар. Для percentage/indexed важен только close.
const _firstValue = BarPrice(open: 90, high: 110, low: 80, close: 100);

/// Инвариант round-trip: fromInternal(toInternal(p)) == p.
void _expectRoundTrip(
  IPriceTransformer t,
  double price, {
  BarPrice firstValue = _firstValue,
  double tolerance = 1e-9,
}) {
  final internal = t.toInternal(price, firstValue);
  final restored = t.fromInternal(internal, firstValue);
  expect(
    restored,
    closeTo(price, tolerance),
    reason: 'round-trip failed for price=$price',
  );
}

void main() {
  group('NormalPriceTransformer', () {
    const t = NormalPriceTransformer();

    test('toInternal возвращает цену без изменений', () {
      expect(t.toInternal(0, _firstValue), 0);
      expect(t.toInternal(100, _firstValue), 100);
      expect(t.toInternal(-42.5, _firstValue), -42.5);
    });

    test('fromInternal возвращает значение без изменений', () {
      expect(t.fromInternal(0, _firstValue), 0);
      expect(t.fromInternal(100, _firstValue), 100);
      expect(t.fromInternal(-42.5, _firstValue), -42.5);
    });

    test('не зависит от firstValue', () {
      const other = BarPrice(open: 1, high: 2, low: 0.5, close: 1);
      expect(t.toInternal(50, other), t.toInternal(50, _firstValue));
    });

    test('round-trip', () {
      for (final p in [0.0, 1.0, 100.0, 12345.678, -50.0]) {
        _expectRoundTrip(t, p);
      }
    });
  });

  group('LogarithmicPriceTransformer', () {
    const t = LogarithmicPriceTransformer();

    test('toInternal = log10(price)', () {
      expect(t.toInternal(1, _firstValue), closeTo(0, 1e-12));
      expect(t.toInternal(10, _firstValue), closeTo(1, 1e-12));
      expect(t.toInternal(100, _firstValue), closeTo(2, 1e-12));
      expect(t.toInternal(1000, _firstValue), closeTo(3, 1e-12));
    });

    test('fromInternal = 10^internal', () {
      expect(t.fromInternal(0, _firstValue), closeTo(1, 1e-9));
      expect(t.fromInternal(1, _firstValue), closeTo(10, 1e-9));
      expect(t.fromInternal(2, _firstValue), closeTo(100, 1e-9));
      expect(t.fromInternal(3, _firstValue), closeTo(1000, 1e-9));
    });

    test('монотонно возрастает', () {
      expect(
        t.toInternal(50, _firstValue) < t.toInternal(150, _firstValue),
        isTrue,
      );
    });

    test('round-trip для положительных цен', () {
      for (final p in [0.01, 1.0, 42.0, 100.0, 999.99]) {
        _expectRoundTrip(t, p, tolerance: 1e-6);
      }
    });
  });

  group('PercentagePriceTransformer', () {
    const t = PercentagePriceTransformer();

    test('базовая цена (== close) даёт 0%', () {
      expect(t.toInternal(100, _firstValue), closeTo(0, 1e-12));
    });

    test('рост на 10% даёт +10', () {
      expect(t.toInternal(110, _firstValue), closeTo(10, 1e-12));
    });

    test('падение на 25% даёт -25', () {
      expect(t.toInternal(75, _firstValue), closeTo(-25, 1e-12));
    });

    test('удвоение цены даёт +100', () {
      expect(t.toInternal(200, _firstValue), closeTo(100, 1e-12));
    });

    test('fromInternal: 0% -> базовая цена', () {
      expect(t.fromInternal(0, _firstValue), closeTo(100, 1e-9));
    });

    test('fromInternal: +50% -> 150', () {
      expect(t.fromInternal(50, _firstValue), closeTo(150, 1e-9));
    });

    test('использует именно close как базу', () {
      const fv = BarPrice(open: 999, high: 999, low: 999, close: 200);
      expect(t.toInternal(200, fv), closeTo(0, 1e-12));
      expect(t.toInternal(300, fv), closeTo(50, 1e-12));
    });

    test('round-trip', () {
      for (final p in [50.0, 100.0, 137.5, 250.0]) {
        _expectRoundTrip(t, p, tolerance: 1e-6);
      }
    });
  });

  group('IndexedTo100PriceTransformer', () {
    const t = IndexedTo100PriceTransformer();

    test('базовая цена (== close) индексируется к 100', () {
      expect(t.toInternal(100, _firstValue), closeTo(100, 1e-12));
    });

    test('рост на 10% -> 110', () {
      expect(t.toInternal(110, _firstValue), closeTo(110, 1e-12));
    });

    test('падение вдвое -> 50', () {
      expect(t.toInternal(50, _firstValue), closeTo(50, 1e-12));
    });

    test('fromInternal: 100 -> базовая цена', () {
      expect(t.fromInternal(100, _firstValue), closeTo(100, 1e-9));
    });

    test('fromInternal: 200 -> удвоенная база', () {
      expect(t.fromInternal(200, _firstValue), closeTo(200, 1e-9));
    });

    test('использует именно close как базу', () {
      const fv = BarPrice(open: 1, high: 1, low: 1, close: 250);
      expect(t.toInternal(250, fv), closeTo(100, 1e-12));
      expect(t.toInternal(500, fv), closeTo(200, 1e-12));
    });

    test('round-trip', () {
      for (final p in [50.0, 100.0, 137.5, 250.0]) {
        _expectRoundTrip(t, p, tolerance: 1e-6);
      }
    });
  });

  group('PriceTransformerResolver', () {
    const resolver = PriceTransformerResolver();

    test('resolve возвращает корректный тип для каждого режима', () {
      expect(
        resolver.resolve(PriceScaleMode.normal),
        isA<NormalPriceTransformer>(),
      );
      expect(
        resolver.resolve(PriceScaleMode.logarithmic),
        isA<LogarithmicPriceTransformer>(),
      );
      expect(
        resolver.resolve(PriceScaleMode.percentage),
        isA<PercentagePriceTransformer>(),
      );
      expect(
        resolver.resolve(PriceScaleMode.indexedTo100),
        isA<IndexedTo100PriceTransformer>(),
      );
    });

    test('resolve покрывает все значения PriceScaleMode', () {
      for (final mode in PriceScaleMode.values) {
        expect(resolver.resolve(mode), isA<IPriceTransformer>());
      }
    });

    test('согласованность: normal-режим эквивалентен identity', () {
      final t = resolver.resolve(PriceScaleMode.normal);
      expect(t.toInternal(123.45, _firstValue), 123.45);
    });
  });

  // Ссылка на math чтобы избежать unused import, если понадобится
  // при расширении набора кейсов (например, произвольные log-базы).
  test('sanity: log10(1000) == 3', () {
    expect(math.log(1000) / math.ln10, closeTo(3, 1e-12));
  });
}
