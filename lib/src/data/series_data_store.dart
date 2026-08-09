import '../core/enums/mismatch_direction.dart';

import 'i_data_source.dart';
import 'models/internal_series_item.dart';

/// Хранилище нормализованных точек одной серии.
/// Элементы упорядочены по возрастанию логического индекса.
class SeriesDataStore implements IDataSource {
  @override
  bool contains(int logicalIndex) {
    // TODO: implement contains
    throw UnimplementedError();
  }

  @override
  InternalSeriesItem? first() {
    // TODO: implement first
    throw UnimplementedError();
  }

  @override
  // TODO: implement isEmpty
  bool get isEmpty => throw UnimplementedError();

  @override
  InternalSeriesItem? last() {
    // TODO: implement last
    throw UnimplementedError();
  }

  @override
  InternalSeriesItem? search(int logicalIndex, MismatchDirection direction) {
    // TODO: implement search
    throw UnimplementedError();
  }

  @override
  void setItems(List<InternalSeriesItem> items) {
    // TODO: implement setItems
  }

  @override
  // TODO: implement size
  int get size => throw UnimplementedError();

  @override
  InternalSeriesItem? valueAt(int index) {
    // TODO: implement valueAt
    throw UnimplementedError();
  }
}
