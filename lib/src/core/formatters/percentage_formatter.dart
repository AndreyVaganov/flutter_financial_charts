import 'i_price_formatter.dart';
import 'precision_from_step.dart';

/// Форматтер процентных значений. Значение печатается как есть
/// (со своим знаком, без принудительного «+») и снабжается суффиксом «%».
/// Точность одиночного значения фиксирована ([precision]);
/// точность делений выводится из шага.
class PercentageFormatter implements IPriceFormatter {
  final int precision;
  final PrecisionFromStep _precisionFromStep;

  const PercentageFormatter({
    this.precision = 2,
    this._precisionFromStep = const PrecisionFromStep(),
  });

  /// Плейсхолдер для невалидных значений: форматтер не должен ронять рендер.
  static const String _invalidPlaceholder = '';

  static const String _suffix = '%';

  @override
  String format(double price) {
    if (!price.isFinite) return _invalidPlaceholder;
    return _format(price, precision);
  }

  @override
  List<String> formatTickmarks(List<double> prices, double step) {
    final tickPrecision = _precisionFromStep.of(step);
    return [
      for (final price in prices)
        price.isFinite ? _format(price, tickPrecision) : _invalidPlaceholder,
    ];
  }

  String _format(double value, int fractionDigits) {
    final text = value.toStringAsFixed(fractionDigits);
    return '${_stripNegativeZero(text)}$_suffix';
  }

  /// [double.toStringAsFixed] с подавлением знака отрицательного нуля:
  /// значения, округляющиеся к нулю, печатаются без минуса.
  static String _stripNegativeZero(String text) {
    if (!text.startsWith('-')) return text;
    final body = text.substring(1);
    final isAllZero = body.split('').every((c) => c == '0' || c == '.');
    return isAllZero ? body : text;
  }
}
