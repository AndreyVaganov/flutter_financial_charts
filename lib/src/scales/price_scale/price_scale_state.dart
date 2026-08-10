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

  set height(double value) {}
  void setPriceRange(IPriceRange? range) {}
  void enterManualMode() {}
  void exitManualMode() {}
  void invalidate() {}
  void applyOptions(PriceScaleOptions options) {}
}
