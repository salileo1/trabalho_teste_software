import 'package:flutter/material.dart';
// A importação 'dart:js' não é mais necessária, então foi removida.
// A importação 'kIsWeb' também não é mais necessária para essa lógica.

import 'package:redline_motors/models/car.dart';
import 'package:redline_motors/services/car_data_source.dart';
import 'package:redline_motors/utils/add_car_dialog.dart';
import 'package:redline_motors/utils/home_body.dart';
import 'package:redline_motors/utils/inherited_cars.dart';
import 'package:redline_motors/utils/top_bar.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // As propriedades da classe permanecem as mesmas.
  late final CarDataSource _ds;
  final ValueNotifier<List<Car>> _cars = ValueNotifier<List<Car>>([]);

  @override
  void initState() {
    super.initState();
    _ds = FirebaseCarDataSource();
    _bootstrap();

    // REMOVIDO: A chamada para _hideLandingUnderFlutter() foi apagada daqui.
  }

  // REMOVIDO: Toda a função _hideLandingUnderFlutter foi apagada.
  // Ela continha o código 'dart:js' para manipular o DOM.

  Future<void> _bootstrap() async {
    final items = await _ds.load();
    _cars.value = items;
  }

  Future<void> _addCar(Car car) async {
    // Para garantir uma melhor experiência do usuário, o novo carro
    // é adicionado ao início da lista imediatamente.
    _cars.value = [car, ..._cars.value];
    await _ds.add(car);
  }

  Future<void> _updateCar(Car car) async {
    final index = _cars.value.indexWhere((c) => c.id == car.id);
    if (index != -1) {
      // Atualiza a lista localmente para uma resposta visual imediata.
      final newList = List<Car>.from(_cars.value);
      newList[index] = car;
      _cars.value = newList;
    }
    // Envia a atualização para o backend.
    await _ds.update(car);
  }

  Future<void> _deleteCar(String carId) async {
    // Remove da lista localmente para uma resposta visual imediata.
    _cars.value = _cars.value.where((c) => c.id != carId).toList();
    // Envia o comando de deleção para o backend.
    await _ds.delete(carId);
  }

  @override
  Widget build(BuildContext context) {
    return InheritedCars(
      notifier: _cars,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6F7),
        appBar: TopBar(onAdd: () async {
          final created = await showDialog<Car>(
            context: context,
            barrierDismissible: false,
            builder: (_) => const AddCarDialog(),
          );
          if (created != null) await _addCar(created);
        }),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            final created = await showDialog<Car>(
              context: context,
              barrierDismissible: false,
              builder: (_) => const AddCarDialog(),
            );
            if (created != null) await _addCar(created);
          },
          label: const Text('Adicionar carro'),
          icon: const Icon(Icons.add),
        ),
        body: HomeBody(onCarUpdated: _updateCar, onCarDeleted: _deleteCar),
      ),
    );
  }
}
