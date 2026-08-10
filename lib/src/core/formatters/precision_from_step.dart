/// Выводит число знаков после запятой из шага между делениями.
/// Единый источник истины для всех форматтеров, зависящих от шага.
class PrecisionFromStep {
  final int maxPrecision;

  const PrecisionFromStep({this.maxPrecision = 8});

  int of(double step) {
    // Вырожденные и невалидные шаги — безопасный ноль.
    if (step.isNaN || step.isInfinite || step <= 0) return 0;

    // Для шагов >= 1 деления различимы целыми подписями.
    if (step >= 1) return 0;

    var precision = 0;
    var scaled = step;

    // Наращиваем точность, пока масштабированное значение не станет
    // ненулевым целым (устойчивость к погрешности double).
    while (precision < maxPrecision && !_isWholeNumber(scaled)) {
      scaled *= 10;
      precision++;
    }

    return precision;
  }

  /// Целым считается только НЕнулевое значение, близкое к целому.
  /// Значение вблизи нуля означает, что число ещё не домножено
  /// до значимого масштаба, а не достигнутую точность.
  static bool _isWholeNumber(double value) {
    final rounded = value.roundToDouble();
    if (rounded == 0) return false;

    final diff = (value - rounded).abs();
    return diff <= _epsilon * value.abs();
  }

  static const double _epsilon = 1e-9;
}
