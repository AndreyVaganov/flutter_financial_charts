import '../../series/i_series.dart';

/// Хранит подключённые к шкале серии-источники в порядке добавления.
class PriceScaleSources {
  final List<ISeries> _sources = <ISeries>[];

  Iterable<ISeries> get all => _sources;
  bool get isEmpty => _sources.isEmpty;

  void add(ISeries source) {
    if (!_sources.contains(source)) _sources.add(source);
  }

  void remove(ISeries source) => _sources.remove(source);
}
