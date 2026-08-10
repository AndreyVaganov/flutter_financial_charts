import '../../core/models/price_range.dart';
import 'price_scale_layout.dart';

/// Переводит внутреннее (уже трансформированное) значение цены в Y-координату
/// и обратно, исходя из ценового диапазона и раскладки.
///
/// Ось Y направлена вниз: максимальное значение диапазона сверху,
/// минимальное — снизу (invertScale инвертирует направление).
class PriceToCoordinateConverter {
  final IPriceRange range;
  final PriceScaleLayout layout;
  final bool invertScale;

  const PriceToCoordinateConverter({
    required this.range,
    required this.layout,
    this.invertScale = false,
  });

  double internalToCoordinate(double internal) {
    return 0;
  }

  double coordinateToInternal(double coordinate) {
    return 0;
  }
}
