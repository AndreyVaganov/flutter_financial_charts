import '../../core/enums/price_scale_mode.dart';
import '../../core/formatters/i_price_formatter.dart';
import '../../core/models/bar_price.dart';
import '../../core/models/price_range.dart';
import '../../core/models/range.dart';
import '../../series/i_series.dart';
import '../../series/options/price_scale_options.dart';
import 'i_price_scale.dart';

class PriceScale implements IPriceScale {
  @override
  // TODO: implement id
  String get id => throw UnimplementedError();

  @override
  double get height => 0;

  @override
  set height(double value) {}

  @override
  void addSource(ISeries source) {
    // TODO: implement addSource
  }

  @override
  void applyOptions(PriceScaleOptions options) {
    // TODO: implement applyOptions
  }

  @override
  double coordinateToPrice(double coordinate, BarPrice firstValue) {
    // TODO: implement coordinateToPrice
    throw UnimplementedError();
  }

  @override
  // TODO: implement formatter
  IPriceFormatter get formatter => throw UnimplementedError();

  @override
  void invalidate() {
    // TODO: implement invalidate
  }

  @override
  // TODO: implement isAutoScale
  bool get isAutoScale => throw UnimplementedError();

  @override
  // TODO: implement isEmpty
  bool get isEmpty => throw UnimplementedError();

  @override
  // TODO: implement mode
  PriceScaleMode get mode => throw UnimplementedError();

  @override
  // TODO: implement options
  PriceScaleOptions get options => throw UnimplementedError();

  @override
  // TODO: implement priceRange
  IPriceRange? get priceRange => throw UnimplementedError();

  @override
  double priceToCoordinate(double price, BarPrice firstValue) {
    // TODO: implement priceToCoordinate
    throw UnimplementedError();
  }

  @override
  void recalculatePriceRange([Range<int>? visibleRange]) {
    // TODO: implement recalculatePriceRange
  }

  @override
  void removeSource(ISeries source) {
    // TODO: implement removeSource
  }

  @override
  void resetToAutoScale() {
    // TODO: implement resetToAutoScale
  }

  @override
  void scrollByPixels(double pixelDelta) {
    // TODO: implement scrollByPixels
  }
}
