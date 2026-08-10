import '../../core/models/price_range.dart';
import 'price_scale_options.dart';

class PriceScaleState {
  PriceScaleOptions _options;
  double _height = 0;
  IPriceRange? _priceRange;
  bool _invalidated = true;

  /// Ручной режим: пользователь скроллил цену вручную.
  /// Пока true — авто-пересчёт диапазона отключён.
  bool _manualMode = false;

  PriceScaleState(this._options);

  PriceScaleOptions get options => _options;
  double get height => _height;
  IPriceRange? get priceRange => _priceRange;

  bool get isAutoScale => _options.autoScale && !_manualMode;
  bool get needsRecalculation => _invalidated;

  /// Смена высоты меняет геометрию шкалы — требуется пересчёт диапазона.
  set height(double value) {
    _height = value;
    invalidate();
  }

  /// Устанавливает актуальный диапазон цен: считаем его свежим,
  /// поэтому снимаем флаг пересчёта.
  void setPriceRange(IPriceRange? range) {
    _priceRange = range;
    _invalidated = false;
  }

  void enterManualMode() => _manualMode = true;

  /// Возврат в авто-режим: диапазон нужно пересчитать заново.
  void exitManualMode() {
    _manualMode = false;
    invalidate();
  }

  void invalidate() => _invalidated = true;

  /// Применяет новые опции. Если пользователь заново включил autoScale,
  /// ручной сдвиг отменяется. Смена опций всегда требует пересчёта.
  void applyOptions(PriceScaleOptions options) {
    _options = options;
    if (options.autoScale) {
      _manualMode = false;
    }
    invalidate();
  }
}
