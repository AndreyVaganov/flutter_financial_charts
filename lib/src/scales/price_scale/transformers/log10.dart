import 'dart:math' as math;

/// Десятичный логарифм как отдельная переиспользуемая операция.
class Log10 {
  const Log10._();

  static double of(double value) => math.log(value) / math.ln10;
}
