import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:redline_motors/models/car.dart';

abstract class CarDataSource {
  Future<List<Car>> load();
  Future<void> add(Car car);
  Future<void> update(Car car);
  Future<void> delete(String carId);
}

class MemoryCarDataSource implements CarDataSource {
  final List<Car> _items = [];
  @override
  Future<List<Car>> load() async => List.unmodifiable(_items);
  @override
  Future<void> add(Car car) async {
    _items.add(car);
  }

  @override
  Future<void> update(Car car) async {
    final idx = _items.indexWhere((c) => c.id == car.id);
    if (idx >= 0) {
      _items[idx] = car;
    }
  }

  @override
  Future<void> delete(String carId) async {
    _items.removeWhere((c) => c.id == carId);
  }
}

class FirebaseCarDataSource implements CarDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final String _collectionName;

  FirebaseCarDataSource({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    String collectionName = 'cars',
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance,
        _collectionName = collectionName;

  CollectionReference<Map<String, dynamic>> get _carsCollection =>
      _firestore.collection(_collectionName);

  @override
  Future<List<Car>> load() async {
    final snap =
        await _carsCollection.orderBy('createdAt', descending: true).get();
    return snap.docs.map((d) => Car.fromDoc(d)).toList();
  }

  @override
  Future<void> add(Car car) async {
    final docRef = (car.id.isNotEmpty)
        ? _carsCollection.doc(car.id)
        : _carsCollection.doc();

    final singleUrl = await _normalizeSingleUrl(car.photoUrl);
    final photos = await _normalizePhotoArray(
      car.photoUrls.isNotEmpty
          ? car.photoUrls
          : (singleUrl != null ? [singleUrl] : const []),
    );

    await docRef.set({
      'brand': car.brand,
      'model': car.model,
      'year': car.year,
      'price': car.price,
      'transmission': car.transmission,
      'fuel': car.fuel,
      'photoUrl': (singleUrl ?? (photos.isNotEmpty ? photos.first : null)),
      'photoUrls': photos,
      'description': car.description,
      'tags': car.tags,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> update(Car car) async {
    final carId = car.id;
    if (carId.isEmpty) {
      throw ArgumentError('update() requer Car.id preenchido');
    }

    final singleUrl = await _normalizeSingleUrl(car.photoUrl);
    final photos = await _normalizePhotoArray(
      car.photoUrls.isNotEmpty
          ? car.photoUrls
          : (singleUrl != null ? [singleUrl] : const []),
    );

    await _carsCollection.doc(carId).update({
      'brand': car.brand,
      'model': car.model,
      'year': car.year,
      'price': car.price,
      'transmission': car.transmission,
      'fuel': car.fuel,
      'photoUrl': (singleUrl ?? (photos.isNotEmpty ? photos.first : null)),
      'photoUrls': photos,
      'description': car.description,
      'tags': car.tags,
    });
  }

  @override
  Future<void> delete(String carId) async {
    if (carId.isEmpty) {
      throw ArgumentError('delete() requer um ID válido');
    }
    await _carsCollection.doc(carId).delete();
  }

  bool _looksLikeGsUrl(String? url) =>
      (url != null && url.trim().toLowerCase().startsWith('gs://'));

  Future<String?> _normalizeSingleUrl(String? url) async {
    if (url == null || url.trim().isEmpty) return null;
    if (_looksLikeGsUrl(url)) {
      return await _gsToHttps(url);
    }
    return url.trim();
  }

  Future<List<String>> _normalizePhotoArray(List<String> urls) async {
    if (urls.isEmpty) return const [];
    final out = <String>[];
    for (final raw in urls) {
      if (raw.trim().isEmpty) continue;
      if (_looksLikeGsUrl(raw)) {
        out.add(await _gsToHttps(raw));
      } else {
        out.add(raw.trim());
      }
    }
    return out;
  }

  Future<String> _gsToHttps(String gsUrl) async {
    final ref = _storage.refFromURL(gsUrl);
    return await ref.getDownloadURL();
  }
}
