import 'package:flutter/material.dart';
import 'package:redline_motors/models/car.dart';
import 'package:redline_motors/utils/car_card.dart';
import 'package:redline_motors/utils/empty_state.dart';
import 'package:redline_motors/utils/hero_strip.dart';
import 'package:redline_motors/utils/inherited_cars.dart';
import 'package:redline_motors/utils/responsive_grid.dart';

class HomeBody extends StatelessWidget {
  final Function(Car) onCarUpdated;
  final Function(String) onCarDeleted;
  const HomeBody(
      {super.key, required this.onCarUpdated, required this.onCarDeleted});

  @override
  Widget build(BuildContext context) {
    final carsVN = InheritedCars.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        const HeroStrip(),
        const SizedBox(height: 24),
        ValueListenableBuilder<List<Car>>(
          valueListenable: carsVN,
          builder: (context, list, _) {
            if (list.isEmpty) return const EmptyState();
            return ResponsiveGrid(children: [
              for (final car in list)
                CarCard(
                    car: car,
                    onCarUpdated: onCarUpdated,
                    onCarDeleted: onCarDeleted),
            ]);
          },
        ),
      ],
    );
  }
}
