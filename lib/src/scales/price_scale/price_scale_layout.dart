import 'price_scale_options.dart' show PriceScaleMargins;

/// Вычисляет доступную для отрисовки высоту с учётом top/bottom margins.
///
/// Модель координат (как в lightweight-charts):
///   Y=0        — верх области шкалы;
///   Y=height   — низ.
/// Полезная область цен занимает [topMargin; height - bottomMargin].
class PriceScaleLayout {
  final double height;
  final PriceScaleMargins margins;

  const PriceScaleLayout({required this.height, required this.margins});

  double get topMargin => height * margins.top;
  double get bottomMargin => height * margins.bottom;

  /// Высота полезной области (без верхнего и нижнего отступов).
  double get innerHeight {
    final inner = height - topMargin - bottomMargin;
    return inner < 0 ? 0 : inner;
  }
}
