import 'package:flutter_financial_charts/src/core/models/price_range.dart';
import 'package:flutter_financial_charts/src/scales/price_scale/price_scale_layout.dart';
import 'package:flutter_financial_charts/src/scales/price_scale/price_scale_options.dart';
import 'package:flutter_financial_charts/src/scales/price_scale/price_to_coordinate_converter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Хелпер для создания конвертера с заданными параметрами.
  PriceToCoordinateConverter makeConverter({
    required double min,
    required double max,
    required double height,
    double topMargin = 0,
    double bottomMargin = 0,
    bool invertScale = false,
  }) {
    return PriceToCoordinateConverter(
      range: PriceRange(min, max),
      layout: PriceScaleLayout(
        height: height,
        margins: PriceScaleMargins(top: topMargin, bottom: bottomMargin),
      ),
      invertScale: invertScale,
    );
  }

  group('PriceToCoordinateConverter.internalToCoordinate', () {
    group('без margins и без инверсии', () {
      late PriceToCoordinateConverter converter;

      setUp(() {
        // range [0; 100], height 100 => innerHeight 100.
        converter = makeConverter(min: 0, max: 100, height: 100);
      });

      test('максимальная цена отображается на верх (Y=0)', () {
        expect(converter.internalToCoordinate(100), closeTo(0, 1e-9));
      });

      test('минимальная цена отображается на низ (Y=height)', () {
        expect(converter.internalToCoordinate(0), closeTo(100, 1e-9));
      });

      test('середина диапазона отображается на середину области', () {
        expect(converter.internalToCoordinate(50), closeTo(50, 1e-9));
      });

      test('линейность: четверть диапазона', () {
        // price=25 => (100-25)/100 * 100 = 75
        expect(converter.internalToCoordinate(25), closeTo(75, 1e-9));
        // price=75 => (100-75)/100 * 100 = 25
        expect(converter.internalToCoordinate(75), closeTo(25, 1e-9));
      });

      test('цена выше диапазона даёт отрицательную координату', () {
        expect(converter.internalToCoordinate(150), closeTo(-50, 1e-9));
      });

      test('цена ниже диапазона даёт координату больше height', () {
        expect(converter.internalToCoordinate(-50), closeTo(150, 1e-9));
      });
    });

    group('со смещённым диапазоном', () {
      test('range [10; 20], height 200', () {
        final converter = makeConverter(min: 10, max: 20, height: 200);
        // innerHeight = 200, length = 10
        expect(converter.internalToCoordinate(20), closeTo(0, 1e-9)); // верх
        expect(converter.internalToCoordinate(10), closeTo(200, 1e-9)); // низ
        expect(converter.internalToCoordinate(15), closeTo(100, 1e-9)); // центр
      });
    });

    group('с margins', () {
      late PriceToCoordinateConverter converter;

      setUp(() {
        // height 100, top 0.2 => 20px, bottom 0.1 => 10px
        // innerHeight = 100 - 20 - 10 = 70
        converter = makeConverter(
          min: 0,
          max: 100,
          height: 100,
          topMargin: 0.2,
          bottomMargin: 0.1,
        );
      });

      test('максимальная цена отображается на topMargin', () {
        expect(converter.internalToCoordinate(100), closeTo(20, 1e-9));
      });

      test('минимальная цена отображается на height - bottomMargin', () {
        expect(converter.internalToCoordinate(0), closeTo(90, 1e-9));
      });

      test('середина диапазона — центр полезной области', () {
        // topMargin + innerHeight/2 = 20 + 35 = 55
        expect(converter.internalToCoordinate(50), closeTo(55, 1e-9));
      });
    });

    group('с инверсией шкалы', () {
      late PriceToCoordinateConverter converter;

      setUp(() {
        converter = makeConverter(
          min: 0,
          max: 100,
          height: 100,
          invertScale: true,
        );
      });

      test('максимальная цена уходит вниз', () {
        expect(converter.internalToCoordinate(100), closeTo(100, 1e-9));
      });

      test('минимальная цена уходит вверх', () {
        expect(converter.internalToCoordinate(0), closeTo(0, 1e-9));
      });

      test('середина остаётся в центре', () {
        expect(converter.internalToCoordinate(50), closeTo(50, 1e-9));
      });
    });
  });

  group('PriceToCoordinateConverter.coordinateToInternal', () {
    group('без margins и без инверсии', () {
      late PriceToCoordinateConverter converter;

      setUp(() {
        converter = makeConverter(min: 0, max: 100, height: 100);
      });

      test('Y=0 => максимальная цена', () {
        expect(converter.coordinateToInternal(0), closeTo(100, 1e-9));
      });

      test('Y=height => минимальная цена', () {
        expect(converter.coordinateToInternal(100), closeTo(0, 1e-9));
      });

      test('центр => середина диапазона', () {
        expect(converter.coordinateToInternal(50), closeTo(50, 1e-9));
      });
    });

    group('с margins', () {
      late PriceToCoordinateConverter converter;

      setUp(() {
        converter = makeConverter(
          min: 0,
          max: 100,
          height: 100,
          topMargin: 0.2,
          bottomMargin: 0.1,
        );
      });

      test('координата topMargin => максимальная цена', () {
        expect(converter.coordinateToInternal(20), closeTo(100, 1e-9));
      });

      test('координата height - bottomMargin => минимальная цена', () {
        expect(converter.coordinateToInternal(90), closeTo(0, 1e-9));
      });
    });

    group('с инверсией', () {
      late PriceToCoordinateConverter converter;

      setUp(() {
        converter = makeConverter(
          min: 0,
          max: 100,
          height: 100,
          invertScale: true,
        );
      });

      test('Y=0 => минимальная цена', () {
        expect(converter.coordinateToInternal(0), closeTo(0, 1e-9));
      });

      test('Y=height => максимальная цена', () {
        expect(converter.coordinateToInternal(100), closeTo(100, 1e-9));
      });
    });
  });

  group('Round-trip (обратимость преобразований)', () {
    test('price -> coord -> price сохраняет значение', () {
      final converter = makeConverter(
        min: 10,
        max: 90,
        height: 300,
        topMargin: 0.15,
        bottomMargin: 0.05,
      );

      for (final price in [10.0, 25.0, 50.0, 73.3, 90.0]) {
        final coord = converter.internalToCoordinate(price);
        final back = converter.coordinateToInternal(coord);
        expect(back, closeTo(price, 1e-9), reason: 'price=$price');
      }
    });

    test('round-trip при инверсии', () {
      final converter = makeConverter(
        min: 0,
        max: 100,
        height: 200,
        invertScale: true,
      );

      for (final price in [0.0, 33.0, 66.0, 100.0]) {
        final coord = converter.internalToCoordinate(price);
        final back = converter.coordinateToInternal(coord);
        expect(back, closeTo(price, 1e-9), reason: 'price=$price');
      }
    });

    test('coord -> price -> coord сохраняет значение', () {
      final converter = makeConverter(
        min: 5,
        max: 15,
        height: 400,
        topMargin: 0.1,
        bottomMargin: 0.1,
      );

      for (final coord in [40.0, 100.0, 200.0, 360.0]) {
        final price = converter.coordinateToInternal(coord);
        final back = converter.internalToCoordinate(price);
        expect(back, closeTo(coord, 1e-9), reason: 'coord=$coord');
      }
    });
  });

  group('Граничные случаи', () {
    test('вырожденный диапазон (min == max) не бросает исключение', () {
      final converter = makeConverter(min: 50, max: 50, height: 100);
      // Контракт для нулевой длины диапазона стоит зафиксировать явно.
      // Ожидаем конечное (не NaN/Infinity) значение.
      final coord = converter.internalToCoordinate(50);
      expect(coord.isFinite, isTrue);
    });

    test('нулевая полезная высота (margins съедают всё)', () {
      final converter = makeConverter(
        min: 0,
        max: 100,
        height: 100,
        topMargin: 0.5,
        bottomMargin: 0.5,
      );
      // innerHeight = 0 => все цены схлопываются в одну координату (topMargin).
      expect(converter.internalToCoordinate(100), closeTo(50, 1e-9));
      expect(converter.internalToCoordinate(0), closeTo(50, 1e-9));
    });
  });
}
