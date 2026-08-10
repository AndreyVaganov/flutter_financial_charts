import '../../core/models/price_range.dart';
import '../../core/models/range.dart';
import 'i_price_range_source.dart';

class PriceRangeCalculator {
  const PriceRangeCalculator();

  /// Объединяет диапазоны всех [sources] в пределах [visibleRange].
  /// null — если ни один источник не дал диапазона.
  IPriceRange? calculate(
    Iterable<IPriceRangeSource> sources,
    Range<int>? visibleRange,
  ) {
    return null;
  }
}
