import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:redline_motors/models/car.dart';
import 'package:redline_motors/utils/add_car_dialog.dart';

Finder fieldByLabel(String label) {
  return find.ancestor(
    of: find.text(label),
    matching: find.byType(TextFormField),
  );
}

void main() {
  group('AddCarDialog (sem Firebase, sem imagens)', () {
    testWidgets('valida campos obrigatórios', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AddCarDialog(),
          ),
        ),
      );

      final salvar = find.text('Salvar Veículo');
      await tester.ensureVisible(salvar);
      await tester.tap(salvar);

      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Informe a marca'), findsOneWidget);
      expect(find.text('Informe o modelo'), findsOneWidget);
    });

    testWidgets('salva carro preenchendo campos', (tester) async {
      final saved = Completer<Car>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AddCarDialog(
              generateIdFn: () => 'abc123',
              onSaved: saved.complete,
            ),
          ),
        ),
      );

      await tester.enterText(fieldByLabel('Marca'), 'Toyota');
      await tester.enterText(fieldByLabel('Modelo'), 'Corolla');

      final salvar = find.text('Salvar Veículo');
      await tester.ensureVisible(salvar);
      await tester.tap(salvar);
      await tester.pumpAndSettle();

      final car = await saved.future;

      expect(car.id, 'abc123');
      expect(car.brand, 'Toyota');
      expect(car.model, 'Corolla');
      expect(car.photoUrls, isEmpty);
      expect(car.photoUrl, isNull);
      expect(car.year, greaterThan(1900));
      expect(car.price, greaterThan(0));
    });

    testWidgets('Ano inválido quando não numérico', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AddCarDialog(
              generateIdFn: () => 'id-x',
              onSaved: (_) {},
            ),
          ),
        ),
      );

      await tester.enterText(fieldByLabel('Marca'), 'Ford');
      await tester.enterText(fieldByLabel('Modelo'), 'Ka');
      await tester.enterText(fieldByLabel('Ano'), 'abcd');

      final salvar = find.text('Salvar Veículo');
      await tester.ensureVisible(salvar);
      await tester.tap(salvar);
      await tester.pump();

      expect(find.text('Ano inválido'), findsOneWidget);
      expect(find.text('Informe a marca'), findsNothing);
      expect(find.text('Informe o modelo'), findsNothing);
    });

    testWidgets('Ano inválido quando fora do intervalo', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AddCarDialog(
              generateIdFn: () => 'id-y',
              onSaved: (_) {},
            ),
          ),
        ),
      );

      await tester.enterText(fieldByLabel('Marca'), 'VW');
      await tester.enterText(fieldByLabel('Modelo'), 'Fusca');

      await tester.enterText(fieldByLabel('Ano'), '1500');
      var salvar = find.text('Salvar Veículo');
      await tester.ensureVisible(salvar);
      await tester.tap(salvar);
      await tester.pump();
      expect(find.text('Ano inválido'), findsOneWidget);

      await tester.enterText(fieldByLabel('Ano'), '2200');
      await tester.tap(salvar);
      await tester.pump();
      expect(find.text('Ano inválido'), findsOneWidget);
    });

    testWidgets('Preço inválido quando não numérico e quando <= 0',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AddCarDialog(
              generateIdFn: () => 'id-z',
              onSaved: (_) {},
            ),
          ),
        ),
      );

      await tester.enterText(fieldByLabel('Marca'), 'Chevrolet');
      await tester.enterText(fieldByLabel('Modelo'), 'Onix');

      await tester.enterText(fieldByLabel('Preço R\$'), 'abc');
      var salvar = find.text('Salvar Veículo');
      await tester.ensureVisible(salvar);
      await tester.tap(salvar);
      await tester.pump();
      expect(find.text('Preço inválido'), findsOneWidget);

      await tester.enterText(fieldByLabel('Preço R\$'), '0');
      await tester.tap(salvar);
      await tester.pump();
      expect(find.text('Preço inválido'), findsOneWidget);
    });

    testWidgets(
        'salva com todos os campos (descrição, tags, câmbio, combustível, ano, preço)',
        (tester) async {
      final saved = Completer<Car>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AddCarDialog(
              generateIdFn: () => 'id-777',
              onSaved: saved.complete,
            ),
          ),
        ),
      );

      await tester.enterText(fieldByLabel('Marca'), 'Honda');
      await tester.enterText(fieldByLabel('Modelo'), 'Civic');

      await tester.enterText(fieldByLabel('Ano'), '2020');
      await tester.enterText(fieldByLabel('Preço R\$'), '123456.78');

      await tester.enterText(fieldByLabel('Câmbio'), 'Manual');
      await tester.enterText(fieldByLabel('Combustível'), 'Diesel');

      await tester.enterText(fieldByLabel('Descrição'), '  Carro excelente  ');
      await tester.enterText(
        fieldByLabel('Tags'),
        '  blindado, automático , , teto solar  ',
      );

      final salvar = find.text('Salvar Veículo');
      await tester.ensureVisible(salvar);
      await tester.tap(salvar);
      await tester.pumpAndSettle();

      final car = await saved.future;

      expect(car.id, 'id-777');
      expect(car.brand, 'Honda');
      expect(car.model, 'Civic');
      expect(car.year, 2020);
      expect(car.price, closeTo(123456.78, 0.0001));

      expect(car.transmission, 'Manual');
      expect(car.fuel, 'Diesel');

      expect(car.description, 'Carro excelente');

      expect(car.tags, equals(['blindado', 'automático', 'teto solar']));

      expect(car.photoUrls, isEmpty);
      expect(car.photoUrl, isNull);
    });
  });
}
