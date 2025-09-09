
import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 64),
        child: Column(
          children: [
            const Icon(Icons.directions_car_filled,
                size: 48, color: Colors.black38),
            const SizedBox(height: 12),
            Text('Nenhum carro cadastrado ainda',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            const Text('Use o botão "Cadastrar carro" para começar.'),
          ],
        ),
      ),
    );
  }
}


