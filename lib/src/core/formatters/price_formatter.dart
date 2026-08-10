import 'i_price_formatter.dart';
import 'precision_from_step.dart';

/// Числовой форматтер цен. Точность одиночного значения фиксирована
/// ([precision]); точность делений выводится из шага.
class PriceFormatter implements IPriceFormatter {
  final int precision;
  final double minMove;
  final PrecisionFromStep _precisionFromStep;

  const PriceFormatter({
    this.precision = 2,
    this.minMove = 0.01,
    this._precisionFromStep = const PrecisionFromStep(),
  });

  @override
  String format(double price) {
    // TODO: implement format
    throw UnimplementedError();
  }

  @override
  List<String> formatTickmarks(List<double> prices, double step) {
    // TODO: implement formatTickmarks
    throw UnimplementedError();
  }
}
