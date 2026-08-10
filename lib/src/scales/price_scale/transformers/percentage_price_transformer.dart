import '../../../core/models/bar_price.dart';
import 'i_price_transformer.dart';

/// Процентная шкала: значение = (price / baseValue - 1) * 100.
/// baseValue — close первого видимого бара (firstValue.close).
class PercentagePriceTransformer implements IPriceTransformer {
  const PercentagePriceTransformer();

  @override
  double toInternal(double price, BarPrice firstValue) {
    final base = firstValue.close;
    if (base == 0) return 0;
    return (price / base - 1) * 100;
  }

  @override
  double fromInternal(double internal, BarPrice firstValue) {
    final base = firstValue.close;
    return (internal / 100 + 1) * base;
  }
}
