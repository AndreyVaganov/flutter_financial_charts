import '../../../core/models/bar_price.dart';

/// Преобразует цену в линейную внутреннюю величину (и обратно),
/// в терминах которой строится ценовой диапазон и координаты.
abstract class IPriceTransformer {
  /// Цена -> внутреннее линейное значение.
  double toInternal(double price, BarPrice firstValue);

  /// Внутреннее линейное значение -> цена.
  double fromInternal(double internal, BarPrice firstValue);
}
