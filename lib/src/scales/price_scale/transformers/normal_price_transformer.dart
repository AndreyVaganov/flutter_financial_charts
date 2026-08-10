import '../../../core/models/bar_price.dart';
import 'i_price_transformer.dart';

/// Линейная шкала: значение = цена.
class NormalPriceTransformer implements IPriceTransformer {
  const NormalPriceTransformer();

  @override
  double toInternal(double price, BarPrice firstValue) {
    return 0;
  }

  @override
  double fromInternal(double internal, BarPrice firstValue) {
    return 0;
  }
}
