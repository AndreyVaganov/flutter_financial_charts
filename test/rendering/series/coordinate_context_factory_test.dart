import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_financial_charts/src/core/models/bar_price.dart';
import 'package:flutter_financial_charts/src/rendering/series/coordinate_context_factory.dart';
import 'package:flutter_financial_charts/src/scales/price_scale/i_price_scale.dart';
import 'package:flutter_financial_charts/src/scales/time_scale/i_time_scale.dart';
import 'package:flutter_financial_charts/src/series/i_series.dart';

class MockTimeScale extends Mock implements ITimeScale {}

class MockPriceScale extends Mock implements IPriceScale {}

class MockSeries extends Mock implements ISeries {}

void main() {
  late MockTimeScale timeScale;
  late MockPriceScale priceScale;
  late MockSeries series;
  late CoordinateContextFactory factory;

  setUp(() {
    timeScale = MockTimeScale();
    priceScale = MockPriceScale();
    series = MockSeries();
    factory = CoordinateContextFactory(timeScale);
  });

  const firstValue = BarPrice(open: 10, high: 20, low: 5, close: 15);

  group('create — ветка "нет priceScale"', () {
    test('возвращает null, если priceScale == null', () {
      when(() => series.priceScale).thenReturn(null);

      expect(factory.create(series), isNull);
    });

    test(
      'не запрашивает firstValue, если priceScale == null (короткое замыкание)',
      () {
        when(() => series.priceScale).thenReturn(null);

        factory.create(series);

        verifyNever(() => series.firstValue());
      },
    );
  });

  group('create — ветка "нет firstValue"', () {
    setUp(() {
      when(() => series.priceScale).thenReturn(priceScale);
    });

    test('возвращает null, если firstValue == null', () {
      when(() => series.firstValue()).thenReturn(null);

      expect(factory.create(series), isNull);
    });
  });

  group('create — happy path', () {
    setUp(() {
      when(() => series.priceScale).thenReturn(priceScale);
      when(() => series.firstValue()).thenReturn(firstValue);
    });

    test('возвращает непустой CoordinateContext', () {
      expect(factory.create(series), isNotNull);
    });

    test('прокидывает timeScale из фабрики', () {
      final ctx = factory.create(series)!;
      expect(ctx.timeScale, same(timeScale));
    });

    test('прокидывает priceScale из серии', () {
      final ctx = factory.create(series)!;
      expect(ctx.priceScale, same(priceScale));
    });

    test('прокидывает firstValue из серии', () {
      final ctx = factory.create(series)!;
      expect(ctx.firstValue, same(firstValue));
    });
  });

  group('create — делегирование координатных методов контекста', () {
    setUp(() {
      when(() => series.priceScale).thenReturn(priceScale);
      when(() => series.firstValue()).thenReturn(firstValue);
    });

    test('xAt делегирует timeScale.indexToCoordinate', () {
      when(() => timeScale.indexToCoordinate(3)).thenReturn(42.0);

      final ctx = factory.create(series)!;

      expect(ctx.xAt(3), 42.0);
      verify(() => timeScale.indexToCoordinate(3)).called(1);
    });

    test('yAt делегирует priceScale.priceToCoordinate с firstValue', () {
      when(
        () => priceScale.priceToCoordinate(15.0, firstValue),
      ).thenReturn(100.0);

      final ctx = factory.create(series)!;

      expect(ctx.yAt(15.0), 100.0);
      verify(() => priceScale.priceToCoordinate(15.0, firstValue)).called(1);
    });

    test('barSpacing делегирует timeScale.barSpacing', () {
      when(() => timeScale.barSpacing).thenReturn(7.5);

      final ctx = factory.create(series)!;

      expect(ctx.barSpacing, 7.5);
    });
  });
}
