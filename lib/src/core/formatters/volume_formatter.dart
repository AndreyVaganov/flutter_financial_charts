import 'i_price_formatter.dart';

/// Приводит объём к компактному виду с суффиксом (K/M/B).
///
/// Значения масштабируются по десятичным порядкам:
///   >= 1e9 -> «B», >= 1e6 -> «M», >= 1e3 -> «K», иначе — без суффикса.
/// [precision] задаёт число знаков после запятой в компактной записи;
/// незначащие нули (и хвостовая точка) обрезаются: 1.50K -> 1.5K, 1.00K -> 1K.
class VolumeFormatter implements IPriceFormatter {
  final int precision;

  const VolumeFormatter({this.precision = 0});

  /// Плейсхолдер для невалидных значений: форматтер не должен ронять рендер.
  static const String _invalidPlaceholder = '';

  /// Пороги масштабирования, от большего к меньшему.
  /// Порядок важен: первый подходящий определяет суффикс.
  static const List<_Scale> _scales = <_Scale>[
    _Scale(1e9, 'B'),
    _Scale(1e6, 'M'),
    _Scale(1e3, 'K'),
  ];

  @override
  String format(double price) {
    if (!price.isFinite) return _invalidPlaceholder;
    return _format(price, precision);
  }

  @override
  List<String> formatTickmarks(List<double> prices, double step) {
    // Компактная запись объёма не зависит от шага между делениями:
    // масштаб выбирается по самому значению. [step] принимается ради
    // контракта IPriceFormatter.
    return [
      for (final price in prices)
        price.isFinite ? _format(price, precision) : _invalidPlaceholder,
    ];
  }

  String _format(double value, int fractionDigits) {
    // Знак обрабатываем отдельно, а масштабирование — на модуле,
    // чтобы пороги сравнивались одинаково для + и -.
    final sign = value < 0 ? '-' : '';
    final magnitude = value.abs();

    for (final scale in _scales) {
      if (magnitude >= scale.threshold) {
        final scaled = magnitude / scale.threshold;
        return _stripNegativeZero(
          '$sign${_toFixed(scaled, fractionDigits)}${scale.suffix}',
        );
      }
    }

    // Диапазон меньше 1000 — без суффикса.
    return _stripNegativeZero('$sign${_toFixed(magnitude, fractionDigits)}');
  }

  /// [double.toStringAsFixed] с обрезкой незначащих нулей и хвостовой точки:
  /// 1.50 -> 1.5, 1.00 -> 1.
  static String _toFixed(double value, int fractionDigits) {
    final text = value.toStringAsFixed(fractionDigits);
    if (!text.contains('.')) return text;

    var end = text.length;
    while (end > 0 && text[end - 1] == '0') {
      end--;
    }
    if (end > 0 && text[end - 1] == '.') {
      end--;
    }
    return text.substring(0, end);
  }

  /// Подавление знака отрицательного нуля: значения, округляющиеся к нулю,
  /// печатаются без минуса ("-0" -> "0", "-0K" -> "0K").
  static String _stripNegativeZero(String text) {
    if (!text.startsWith('-')) return text;

    final body = text.substring(1);
    final isAllZeroNumeric = body
        .split('')
        .every((c) => c == '0' || c == '.' || _isSuffix(c));
    return isAllZeroNumeric ? body : text;
  }

  static bool _isSuffix(String c) => c == 'K' || c == 'M' || c == 'B';
}

/// Порог масштабирования и его суффикс.
class _Scale {
  final double threshold;
  final String suffix;

  const _Scale(this.threshold, this.suffix);
}
