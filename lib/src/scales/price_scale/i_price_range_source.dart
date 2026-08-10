import '../../core/models/price_range.dart';
import '../../core/models/range.dart';

/// Источник ценового диапазона для авто-масштабирования шкалы.
/// Реализуется серией.
abstract class IPriceRangeSource {
  /// Ценовой диапазон в пределах видимого логического диапазона [visibleRange].
  /// null — если у источника нет данных в этом диапазоне.
  IPriceRange? priceRangeForRange(Range<int>? visibleRange);
}
