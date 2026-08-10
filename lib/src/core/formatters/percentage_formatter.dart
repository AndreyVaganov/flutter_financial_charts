import 'i_price_formatter.dart';
import 'precision_from_step.dart';

class PercentageFormatter implements IPriceFormatter {
  final int precision;
  final PrecisionFromStep _precisionFromStep;

  const PercentageFormatter({
    this.precision = 2,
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
