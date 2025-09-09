import 'package:cloud_firestore/cloud_firestore.dart';

class Car {
  final String id;
  String brand;
  String model;
  int year;
  double price;
  String transmission;
  String fuel;
  String? photoUrl;
  List<String> photoUrls;

  String? description;
  List<String> tags;

  Car({
    required this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.price,
    this.transmission = 'Automático',
    this.fuel = 'Flex',
    this.photoUrl,
    this.photoUrls = const [],
    this.description,
    this.tags = const [],
  });

  Map<String, dynamic> toMap() => {
        'brand': brand,
        'model': model,
        'year': year,
        'price': price,
        'transmission': transmission,
        'fuel': fuel,
        'photoUrl': photoUrl,
        'photoUrls': photoUrls,
        'description': description,
        'tags': tags,
      };

  static Car fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Car(
      id: doc.id,
      brand: d['brand'] ?? '',
      model: d['model'] ?? '',
      year: (d['year'] ?? 0) as int,
      price: (d['price'] ?? 0).toDouble(),
      transmission: d['transmission'] ?? 'Automático',
      fuel: d['fuel'] ?? 'Flex',
      photoUrl: d['photoUrl'],
      photoUrls: (d['photoUrls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      // 👇 novos mapeamentos
      description: (d['description'] as String?)?.trim(),
      tags: (d['tags'] as List<dynamic>?)
              ?.map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList() ??
          const [],
    );
  }

  Car copyWith({
    String? id,
    String? brand,
    String? model,
    int? year,
    double? price,
    String? transmission,
    String? fuel,
    List<String>? photoUrls,
    String? photoUrl,
    String? description,
    List<String>? tags,
  }) {
    return Car(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      price: price ?? this.price,
      transmission: transmission ?? this.transmission,
      fuel: fuel ?? this.fuel,
      photoUrls: photoUrls ?? this.photoUrls,
      photoUrl: photoUrl ?? this.photoUrl,
      description: description ?? this.description,
      tags: tags ?? this.tags,
    );
  }
}
