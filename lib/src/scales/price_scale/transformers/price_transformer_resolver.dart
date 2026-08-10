import '../../../core/enums/price_scale_mode.dart';
import 'i_price_transformer.dart';
import 'i_price_transformer_resolver.dart';
import 'indexed_to_100_price_transformer.dart';
import 'logarithmic_price_transformer.dart';
import 'normal_price_transformer.dart';
import 'percentage_price_transformer.dart';

/// Сопоставляет режим ценовой шкалы соответствующему трансформеру.
class PriceTransformerResolver implements IPriceTransformerResolver {
  final IPriceTransformer _normal;
  final IPriceTransformer _logarithmic;
  final IPriceTransformer _percentage;
  final IPriceTransformer _indexedTo100;

  const PriceTransformerResolver({
    this._normal = const NormalPriceTransformer(),
    this._logarithmic = const LogarithmicPriceTransformer(),
    this._percentage = const PercentagePriceTransformer(),
    this._indexedTo100 = const IndexedTo100PriceTransformer(),
  });

  @override
  IPriceTransformer resolve(PriceScaleMode mode) {
    switch (mode) {
      case PriceScaleMode.normal:
        return _normal;
      case PriceScaleMode.logarithmic:
        return _logarithmic;
      case PriceScaleMode.percentage:
        return _percentage;
      case PriceScaleMode.indexedTo100:
        return _indexedTo100;
    }
  }
}
