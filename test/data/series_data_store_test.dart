import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_financial_charts/src/core/enums/mismatch_direction.dart';
import 'package:flutter_financial_charts/src/data/models/internal_series_item.dart';
import 'package:flutter_financial_charts/src/data/series_data_store.dart';

InternalSeriesItem _item(int index) => InternalSeriesItem(
  index: index,
  timestamp: index * 1000,
  originalTime: index,
  values: [0, 0, 0, index.toDouble()],
);

void main() {
  late SeriesDataStore store;

  setUp(() => store = SeriesDataStore());

  group('пустое хранилище', () {
    test('isEmpty == true, size == 0', () {
      expect(store.isEmpty, isTrue);
      expect(store.size, 0);
    });

    test('first/last/valueAt возвращают null', () {
      expect(store.first(), isNull);
      expect(store.last(), isNull);
      expect(store.valueAt(0), isNull);
    });

    test('contains == false для любого индекса', () {
      expect(store.contains(0), isFalse);
      expect(store.contains(100), isFalse);
    });

    test('search возвращает null при любом направлении', () {
      expect(store.search(0, MismatchDirection.none), isNull);
      expect(store.search(0, MismatchDirection.nearestLeft), isNull);
      expect(store.search(0, MismatchDirection.nearestRight), isNull);
    });
  });

  group('setItems', () {
    test('заполняет хранилище и обновляет size/isEmpty', () {
      store.setItems([_item(0), _item(1), _item(2)]);
      expect(store.isEmpty, isFalse);
      expect(store.size, 3);
    });

    test('повторный вызов полностью заменяет данные', () {
      store.setItems([_item(0), _item(1), _item(2)]);
      store.setItems([_item(5)]);
      expect(store.size, 1);
      expect(store.first()!.index, 5);
      expect(store.last()!.index, 5);
    });

    test('очищает хранилище при пустом списке', () {
      store.setItems([_item(0)]);
      store.setItems([]);
      expect(store.isEmpty, isTrue);
      expect(store.size, 0);
    });
  });

  group('first / last', () {
    test('возвращают крайние по порядку элементы', () {
      store.setItems([_item(10), _item(20), _item(30)]);
      expect(store.first()!.index, 10);
      expect(store.last()!.index, 30);
    });
  });

  group('valueAt (доступ по позиции в хранилище)', () {
    setUp(() => store.setItems([_item(10), _item(20), _item(30)]));

    test('возвращает элемент по позиции', () {
      expect(store.valueAt(0)!.index, 10);
      expect(store.valueAt(1)!.index, 20);
      expect(store.valueAt(2)!.index, 30);
    });

    test('возвращает null при выходе за границы', () {
      expect(store.valueAt(-1), isNull);
      expect(store.valueAt(3), isNull);
    });
  });

  group('contains (по логическому индексу)', () {
    setUp(() => store.setItems([_item(0), _item(2), _item(4)]));

    test('true для существующих логических индексов', () {
      expect(store.contains(0), isTrue);
      expect(store.contains(2), isTrue);
      expect(store.contains(4), isTrue);
    });

    test('false для отсутствующих (в т.ч. внутри разрежённого диапазона)', () {
      expect(store.contains(1), isFalse);
      expect(store.contains(3), isFalse);
      expect(store.contains(5), isFalse);
      expect(store.contains(-1), isFalse);
    });
  });

  group('search — MismatchDirection.none (точное совпадение)', () {
    setUp(() => store.setItems([_item(0), _item(2), _item(4)]));

    test('возвращает элемент при точном совпадении', () {
      expect(store.search(2, MismatchDirection.none)!.index, 2);
    });

    test('возвращает null при отсутствии точного совпадения', () {
      expect(store.search(1, MismatchDirection.none), isNull);
      expect(store.search(5, MismatchDirection.none), isNull);
    });
  });

  group('search — MismatchDirection.nearestLeft', () {
    setUp(() => store.setItems([_item(0), _item(2), _item(4)]));

    test('точное совпадение имеет приоритет', () {
      expect(store.search(2, MismatchDirection.nearestLeft)!.index, 2);
    });

    test('находит ближайший слева при промахе', () {
      expect(store.search(3, MismatchDirection.nearestLeft)!.index, 2);
      expect(store.search(1, MismatchDirection.nearestLeft)!.index, 0);
    });

    test('за правой границей возвращает последний', () {
      expect(store.search(100, MismatchDirection.nearestLeft)!.index, 4);
    });

    test('левее первого элемента возвращает null', () {
      expect(store.search(-1, MismatchDirection.nearestLeft), isNull);
    });
  });

  group('search — MismatchDirection.nearestRight', () {
    setUp(() => store.setItems([_item(0), _item(2), _item(4)]));

    test('точное совпадение имеет приоритет', () {
      expect(store.search(2, MismatchDirection.nearestRight)!.index, 2);
    });

    test('находит ближайший справа при промахе', () {
      expect(store.search(1, MismatchDirection.nearestRight)!.index, 2);
      expect(store.search(3, MismatchDirection.nearestRight)!.index, 4);
    });

    test('левее первого элемента возвращает первый', () {
      expect(store.search(-1, MismatchDirection.nearestRight)!.index, 0);
    });

    test('правее последнего элемента возвращает null', () {
      expect(store.search(100, MismatchDirection.nearestRight), isNull);
    });
  });

  group('корректность бинарного поиска на большом наборе', () {
    setUp(() {
      // разрежённые чётные индексы: 0,2,4,...,1998
      store.setItems([for (var i = 0; i < 1000; i++) _item(i * 2)]);
    });

    test('contains для чётных / нечётных', () {
      expect(store.contains(500), isTrue);
      expect(store.contains(501), isFalse);
    });

    test('nearestLeft / nearestRight для нечётного индекса', () {
      expect(store.search(501, MismatchDirection.nearestLeft)!.index, 500);
      expect(store.search(501, MismatchDirection.nearestRight)!.index, 502);
    });
  });
}
