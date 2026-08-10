import 'dart:math' as math;

import '../../../core/models/bar_price.dart';
import 'i_price_transformer.dart';
import 'log10.dart';

/// Логарифмическая шкала. Работает в пространстве log10(price).
class LogarithmicPriceTransformer implements IPriceTransformer {
  static const double _epsilon = 2.220446049250313e-16;

  const LogarithmicPriceTransformer();

  @override
  double toInternal(double price, BarPrice firstValue) =>
      Log10.of(price <= 0 ? _epsilon : price);

  @override
  double fromInternal(double internal, BarPrice firstValue) =>
      math.pow(10, internal).toDouble();
}
