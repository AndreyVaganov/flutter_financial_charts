import '../../core/models/price_range.dart';
import '../../core/models/range.dart';
import 'i_price_range_source.dart';

/// Вычисляет объединённый ценовой диапазон по набору источников.
class PriceRangeCalculator {
  const PriceRangeCalculator();

  /// Объединяет диапазоны всех [sources] в пределах [visibleRange].
  /// null — если ни один источник не дал диапазона.
  IPriceRange? calculate(
    Iterable<IPriceRangeSource> sources,
    Range<int>? visibleRange,
  ) {
    IPriceRange? merged;
    for (final source in sources) {
      final range = source.priceRangeForRange(visibleRange);
      if (range == null) continue;
      merged = merged == null ? range : merged.merge(range);
    }
    return merged;
  }
}
