import 'package:flutter/material.dart';
import 'package:redline_motors/models/car.dart';

class InheritedCars extends InheritedNotifier<ValueNotifier<List<Car>>> {
  const InheritedCars(
      {super.key, required super.notifier, required super.child});
  static ValueNotifier<List<Car>> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InheritedCars>()!.notifier!;
}
