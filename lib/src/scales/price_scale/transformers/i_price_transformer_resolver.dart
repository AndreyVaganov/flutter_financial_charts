import '../../../core/enums/price_scale_mode.dart';
import 'i_price_transformer.dart';

abstract class IPriceTransformerResolver {
  IPriceTransformer resolve(PriceScaleMode mode);
}
