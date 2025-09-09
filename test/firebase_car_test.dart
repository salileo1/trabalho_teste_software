import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_storage_mocks/firebase_storage_mocks.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:redline_motors/models/car.dart';
import 'package:redline_motors/services/car_data_source.dart';

void main() {
  late FirebaseCarDataSource dataSource;
  late FakeFirebaseFirestore fakeFirestore;
  late MockFirebaseStorage mockStorage;

  final testCar = Car(
    id: 'test-car-123',
    brand: 'Ferrari',
    model: 'F40',
    year: 1992,
    price: 1500000.00,
    transmission: 'Manual',
    fuel: 'Gasolina',
    photoUrls: ['https://example.com/f40.jpg'],
    description: 'Um clássico.',
    tags: ['esportivo'],
  );

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    mockStorage = MockFirebaseStorage();
    dataSource = FirebaseCarDataSource(
      firestore: fakeFirestore,
      storage: mockStorage,
    );
  });

  group('FirebaseCarDataSource with Fakes', () {
    test('deve adicionar um carro e ele deve existir no banco de dados fake',
        () async {
      await dataSource.add(testCar);

      final snapshot =
          await fakeFirestore.collection('cars').doc(testCar.id).get();

      expect(snapshot.exists, isTrue);
      expect(snapshot.data()?['model'], 'F40');
    });

    test('deve carregar uma lista de carros do banco de dados', () async {
      await fakeFirestore
          .collection('cars')
          .doc('car1')
          .set({'model': 'Model A', 'createdAt': Timestamp.now()});
      await fakeFirestore
          .collection('cars')
          .doc('car2')
          .set({'model': 'Model B', 'createdAt': Timestamp.now()});

      final cars = await dataSource.load();

      expect(cars, isNotEmpty);
      expect(cars.length, 2);
      expect(cars.map((c) => c.model), containsAll(['Model A', 'Model B']));
    });

    test('deve atualizar um carro existente no banco de dados', () async {
      await dataSource.add(testCar);

      final updatedCar =
          testCar.copyWith(price: 1600000.00, tags: ['esportivo', 'raro']);
      await dataSource.update(updatedCar);

      final snapshot =
          await fakeFirestore.collection('cars').doc(testCar.id).get();
      expect(snapshot.data()?['price'], 1600000.00);
      expect(snapshot.data()?['tags'], contains('raro'));
    });

    test('deve deletar um carro do banco de dados', () async {
      await dataSource.add(testCar);

      var snapshot =
          await fakeFirestore.collection('cars').doc(testCar.id).get();
      expect(snapshot.exists, isTrue);

      await dataSource.delete(testCar.id);

      snapshot = await fakeFirestore.collection('cars').doc(testCar.id).get();
      expect(snapshot.exists, isFalse);
    });

    group('Normalização de URL do Storage', () {
      test('deve normalizar uma URL gs:// se o objeto existir no mock storage',
          () async {
        const gsUrl = 'gs://some-bucket/image.jpg';
        final mockReference = mockStorage.refFromURL(gsUrl);
        await mockReference.putData(Uint8List.fromList([1, 2, 3]));

        final carWithGsUrl = testCar.copyWith(photoUrls: [gsUrl]);

        await dataSource.add(carWithGsUrl);

        final snapshot =
            await fakeFirestore.collection('cars').doc(carWithGsUrl.id).get();
        final data = snapshot.data();

        expect(data?['photoUrls'].first,
            startsWith('https://firebasestorage.googleapis.com/'));
      });

      test(
          'deve lançar um erro ao normalizar URL gs:// se o objeto NÃO existir',
          () async {
        final carWithNonExistentGsUrl = testCar
            .copyWith(photoUrls: ['gs://some-bucket/non-existent-image.jpg']);

        expect(
          () => dataSource.add(carWithNonExistentGsUrl),
          throwsA(isA<FirebaseException>().having(
            (e) => e.code,
            'code',
            'object-not-found',
          )),
        );
      });
    });
  });
}
