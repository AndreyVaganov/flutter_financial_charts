import '../../../core/models/bar_price.dart';
import 'i_price_transformer.dart';

/// Индексирование к 100: значение = (price / baseValue) * 100.
class IndexedTo100PriceTransformer implements IPriceTransformer {
  const IndexedTo100PriceTransformer();

  @override
  double toInternal(double price, BarPrice firstValue) {
    final base = firstValue.close;
    if (base == 0) return 100;
    return (price / base) * 100;
  }

  @override
  double fromInternal(double internal, BarPrice firstValue) {
    final base = firstValue.close;
    return (internal / 100) * base;
  }
}
