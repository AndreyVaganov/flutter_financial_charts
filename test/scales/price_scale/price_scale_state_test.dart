import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_financial_charts/src/core/models/price_range.dart';
import 'package:flutter_financial_charts/src/scales/price_scale/price_scale_options.dart';
import 'package:flutter_financial_charts/src/scales/price_scale/price_scale_state.dart';

void main() {
  late PriceScaleState state;

  const autoScaleOptions = PriceScaleOptions(autoScale: true);
  const manualScaleOptions = PriceScaleOptions(autoScale: false);

  group('PriceScaleState — начальное состояние', () {
    setUp(() {
      state = PriceScaleState(autoScaleOptions);
    });

    test('хранит переданные опции', () {
      expect(state.options, same(autoScaleOptions));
    });

    test('высота по умолчанию равна 0', () {
      expect(state.height, 0);
    });

    test('диапазон цен изначально null', () {
      expect(state.priceRange, isNull);
    });

    test('изначально требуется пересчёт', () {
      expect(state.needsRecalculation, isTrue);
    });

    test('при autoScale:true и без ручного режима isAutoScale == true', () {
      expect(state.isAutoScale, isTrue);
    });
  });

  group('PriceScaleState — height', () {
    setUp(() => state = PriceScaleState(autoScaleOptions));

    test('сеттер сохраняет значение', () {
      state.height = 320.5;
      expect(state.height, 320.5);
    });

    test('повторная установка перезаписывает значение', () {
      state.height = 100;
      state.height = 250;
      expect(state.height, 250);
    });

    test('допускает установку нуля', () {
      state.height = 150;
      state.height = 0;
      expect(state.height, 0);
    });
  });

  group('PriceScaleState — setPriceRange', () {
    setUp(() => state = PriceScaleState(autoScaleOptions));

    test('сохраняет переданный диапазон', () {
      const range = PriceRange(10, 90);
      state.setPriceRange(range);
      expect(state.priceRange, same(range));
    });

    test('позволяет сбросить диапазон в null', () {
      state.setPriceRange(const PriceRange(10, 90));
      state.setPriceRange(null);
      expect(state.priceRange, isNull);
    });

    // КОНТРАКТ (1): установка актуального диапазона снимает флаг пересчёта.
    test('снимает флаг needsRecalculation', () {
      expect(state.needsRecalculation, isTrue);
      state.setPriceRange(const PriceRange(10, 90));
      expect(state.needsRecalculation, isFalse);
    });
  });

  group('PriceScaleState — ручной / авто режим', () {
    test('enterManualMode отключает автоскейл', () {
      state = PriceScaleState(autoScaleOptions);
      expect(state.isAutoScale, isTrue);

      state.enterManualMode();
      expect(state.isAutoScale, isFalse);
    });

    test('exitManualMode возвращает автоскейл (при autoScale:true)', () {
      state = PriceScaleState(autoScaleOptions);
      state.enterManualMode();
      expect(state.isAutoScale, isFalse);

      state.exitManualMode();
      expect(state.isAutoScale, isTrue);
    });

    // КОНТРАКТ (2): выход из ручного режима требует пересчёта диапазона.
    test('exitManualMode инвалидирует состояние', () {
      state = PriceScaleState(autoScaleOptions);
      state.setPriceRange(const PriceRange(10, 90)); // снимаем флаг
      expect(state.needsRecalculation, isFalse);

      state.exitManualMode();
      expect(state.needsRecalculation, isTrue);
    });

    test(
      'при autoScale:false isAutoScale всегда false, даже без ручного режима',
      () {
        state = PriceScaleState(manualScaleOptions);
        expect(state.isAutoScale, isFalse);
      },
    );

    test(
      'при autoScale:false вход в ручной режим не делает isAutoScale true',
      () {
        state = PriceScaleState(manualScaleOptions);
        state.enterManualMode();
        expect(state.isAutoScale, isFalse);
        state.exitManualMode();
        expect(state.isAutoScale, isFalse);
      },
    );

    test('повторный enterManualMode идемпотентен', () {
      state = PriceScaleState(autoScaleOptions);
      state.enterManualMode();
      state.enterManualMode();
      expect(state.isAutoScale, isFalse);
    });
  });

  group('PriceScaleState — invalidate', () {
    setUp(() => state = PriceScaleState(autoScaleOptions));

    test('выставляет needsRecalculation в true', () {
      state.setPriceRange(const PriceRange(10, 90)); // снимаем флаг
      expect(state.needsRecalculation, isFalse);

      state.invalidate();
      expect(state.needsRecalculation, isTrue);
    });

    test('повторный вызов не ломает состояние', () {
      state.invalidate();
      state.invalidate();
      expect(state.needsRecalculation, isTrue);
    });
  });

  group('PriceScaleState — applyOptions', () {
    test('заменяет опции', () {
      state = PriceScaleState(autoScaleOptions);
      state.applyOptions(manualScaleOptions);
      expect(state.options, same(manualScaleOptions));
    });

    test('переключение autoScale:true -> false отключает автоскейл', () {
      state = PriceScaleState(autoScaleOptions);
      expect(state.isAutoScale, isTrue);

      state.applyOptions(manualScaleOptions);
      expect(state.isAutoScale, isFalse);
    });

    test('переключение autoScale:false -> true включает автоскейл', () {
      state = PriceScaleState(manualScaleOptions);
      expect(state.isAutoScale, isFalse);

      state.applyOptions(autoScaleOptions);
      expect(state.isAutoScale, isTrue);
    });

    // КОНТРАКТ (1): смена опций требует пересчёта диапазона.
    test('applyOptions инвалидирует состояние', () {
      state = PriceScaleState(autoScaleOptions);
      state.setPriceRange(const PriceRange(10, 90));
      expect(state.needsRecalculation, isFalse);

      state.applyOptions(manualScaleOptions);
      expect(state.needsRecalculation, isTrue);
    });

    // КОНТРАКТ (3): повторное включение autoScale отменяет ручной сдвиг.
    test('applyOptions с autoScale:true сбрасывает ручной режим', () {
      state = PriceScaleState(autoScaleOptions);
      state.enterManualMode();
      expect(state.isAutoScale, isFalse);

      state.applyOptions(autoScaleOptions);
      expect(state.isAutoScale, isTrue);
    });

    // КОНТРАКТ (3): applyOptions с autoScale:false не включает автоскейл —
    // isAutoScale остаётся false.
    test('applyOptions с autoScale:false оставляет isAutoScale == false', () {
      state = PriceScaleState(autoScaleOptions);
      state.enterManualMode();

      state.applyOptions(manualScaleOptions);
      expect(state.isAutoScale, isFalse);
    });

    // После сброса ручного режима через autoScale:true состояние
    // остаётся авто при повторных применениях авто-опций.
    test(
      'после сброса ручного режима через autoScale:true состояние остаётся авто',
      () {
        state = PriceScaleState(autoScaleOptions);
        state.enterManualMode();

        state.applyOptions(autoScaleOptions); // сброс _manualMode
        expect(state.isAutoScale, isTrue);

        state.applyOptions(autoScaleOptions);
        expect(state.isAutoScale, isTrue);
      },
    );
  });
}
