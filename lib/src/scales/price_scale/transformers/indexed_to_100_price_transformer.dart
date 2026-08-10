import '../../../core/models/bar_price.dart';
import 'i_price_transformer.dart';

/// Индексирование к 100: значение = (price / baseValue) * 100.
class IndexedTo100PriceTransformer implements IPriceTransformer {
  const IndexedTo100PriceTransformer();

  @override
  double toInternal(double price, BarPrice firstValue) {
    return 0;
  }

  @override
  double fromInternal(double internal, BarPrice firstValue) {
    return 0;
  }
}
