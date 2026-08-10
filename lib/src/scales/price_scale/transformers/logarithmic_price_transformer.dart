import '../../../core/models/bar_price.dart';
import 'i_price_transformer.dart';

/// Логарифмическая шкала. Работает в пространстве log10(price).
class LogarithmicPriceTransformer implements IPriceTransformer {
  const LogarithmicPriceTransformer();

  @override
  double toInternal(double price, BarPrice firstValue) {
    return 0;
  }

  @override
  double fromInternal(double internal, BarPrice firstValue) {
    return 0;
  }
}
