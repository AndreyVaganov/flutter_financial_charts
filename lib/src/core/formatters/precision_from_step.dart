/// Выводит число знаков после запятой из шага между делениями.
/// Единый источник истины для всех форматтеров, зависящих от шага.
class PrecisionFromStep {
  final int maxPrecision;

  const PrecisionFromStep({this.maxPrecision = 8});

  int of(double step) {
    return 0;
  }
}
