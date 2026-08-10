import '../../core/enums/price_scale_mode.dart';
import '../../core/formatters/i_price_formatter.dart';
import '../../core/models/bar_price.dart';
import '../../core/models/price_range.dart';
import '../../core/models/range.dart';
import '../../series/i_series.dart';
import 'i_price_scale.dart';
import 'price_scale_options.dart';
import 'price_scale_sources.dart';
import 'price_scale_state.dart';

class PriceScale implements IPriceScale {
  @override
  String get id => "";

  // final PriceScaleState _state;
  // final PriceScaleSources _sources;

  @override
  double get height => 0;

  @override
  set height(double value) {}

  @override
  // TODO: implement formatter
  IPriceFormatter get formatter => throw UnimplementedError();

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
  @override
  void invalidate() {
    // TODO: implement invalidate
  }
}
