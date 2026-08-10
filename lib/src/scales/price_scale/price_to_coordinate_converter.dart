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
    final span = range.length;
    if (span == 0) return layout.topMargin;

    final normalized = (internal - range.minValue) / span; // 0..1 снизу вверх
    final position = invertScale ? normalized : 1 - normalized;
    return layout.topMargin + position * layout.innerHeight;
  }

  double coordinateToInternal(double coordinate) {
    final inner = layout.innerHeight;
    if (inner == 0) return range.minValue;

    final position = (coordinate - layout.topMargin) / inner;
    final normalized = invertScale ? position : 1 - position;
    return range.minValue + normalized * range.length;
  }
}
