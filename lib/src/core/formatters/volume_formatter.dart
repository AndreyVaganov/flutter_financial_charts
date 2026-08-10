import 'i_price_formatter.dart';

/// Приводит объём к компактному виду с суффиксом (K/M/B).
class VolumeFormatter implements IPriceFormatter {
  final int precision;

  const VolumeFormatter({this.precision = 0});

  @override
  String format(double price) {
    // TODO: implement format
    throw UnimplementedError();
  }

  @override
  List<String> formatTickmarks(List<double> prices, double step) {
    // TODO: implement formatTickmarks
    throw UnimplementedError();
  }
}
