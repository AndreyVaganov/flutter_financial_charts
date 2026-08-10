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

  /// Плейсхолдер для невалидных значений: форматтер не должен ронять рендер.
  static const String _invalidPlaceholder = '';

  @override
  String format(double price) {
    if (!price.isFinite) return _invalidPlaceholder;

    final snapped = _snapToMinMove(price);
    return _toFixed(snapped, precision);
  }

  @override
  List<String> formatTickmarks(List<double> prices, double step) {
    final tickPrecision = _precisionFromStep.of(step);
    return [
      for (final price in prices)
        price.isFinite ? _toFixed(price, tickPrecision) : _invalidPlaceholder,
    ];
  }

  /// Привязка к ближайшему кратному minMove.
  /// При невалидном minMove (<=0) привязка отключается.
  double _snapToMinMove(double price) {
    if (minMove <= 0 || !minMove.isFinite) return price;
    return (price / minMove).roundToDouble() * minMove;
  }

  /// [double.toStringAsFixed] с подавлением знака отрицательного нуля:
  /// значения, округляющиеся к нулю, печатаются без минуса.
  String _toFixed(double value, int fractionDigits) {
    final text = value.toStringAsFixed(fractionDigits);
    return _stripNegativeZero(text);
  }

  static String _stripNegativeZero(String text) {
    if (!text.startsWith('-')) return text;
    // "-0", "-0.0", "-0.00" ... -> без минуса.
    final body = text.substring(1);
    final isAllZero = body.split('').every((c) => c == '0' || c == '.');
    return isAllZero ? body : text;
  }
}
