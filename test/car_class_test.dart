import 'package:flutter_test/flutter_test.dart';
import 'package:redline_motors/models/car.dart';
import 'package:redline_motors/services/car_data_source.dart';

Car makeCar({
  String id = '1',
  String brand = 'Honda',
  String model = 'Civic',
  int year = 2020,
  double price = 100000,
  String transmission = 'AT',
  String fuel = 'Flex',
  String? photoUrl,
  List<String> photoUrls = const [],
  String description = 'ok',
  List<String> tags = const ['sedan'],
}) {
  return Car(
    id: id,
    brand: brand,
    model: model,
    year: year,
    price: price,
    transmission: transmission,
    fuel: fuel,
    photoUrl: photoUrl,
    photoUrls: photoUrls,
    description: description,
    tags: tags,
  );
}

void main() {
  group('MemoryCarDataSource', () {
    late MemoryCarDataSource ds;

    setUp(() {
      ds = MemoryCarDataSource();
    });

    test('load() começa vazio', () async {
      final items = await ds.load();
      expect(items, isEmpty);
    });

    test('add() insere e load() devolve imutável', () async {
      final car = makeCar(id: 'A');
      await ds.add(car);

      final items = await ds.load();
      expect(items.length, 1);
      expect(items.first.id, 'A');

      expect(() => items.add(car), throwsUnsupportedError);
    });

    test('update() altera item existente', () async {
      final car = makeCar(id: 'B', brand: 'VW');
      await ds.add(car);

      final updated = makeCar(id: 'B', brand: 'VW', model: 'Golf');
      await ds.update(updated);

      final items = await ds.load();
      expect(items.single.model, 'Golf');
    });

    test('delete() remove pelo id', () async {
      await ds.add(makeCar(id: 'C'));
      await ds.add(makeCar(id: 'D'));

      await ds.delete('C');
      final items = await ds.load();
      expect(items.map((c) => c.id), ['D']);
    });

    test('update() em id inexistente não lança e não altera lista', () async {
      await ds.add(makeCar(id: 'X'));
      await ds.update(makeCar(id: 'NOPE', model: 'Nada'));

      final items = await ds.load();
      expect(items.single.id, 'X');
    });
  });
}
