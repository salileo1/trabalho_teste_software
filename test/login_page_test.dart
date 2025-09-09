// login_page_test.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:redline_motors/screens/login_page.dart';

// Helper para achar TextFields pelo label
Finder findByLabelText(String label) {
  return find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.labelText == label,
  );
}

void main() {
  group('LoginPage UI Tests (sem Firebase)', () {
    testWidgets('mostra indicador de progresso ao clicar em Entrar',
        (WidgetTester tester) async {
      final pending = Completer<void>(); // não completa até assert

      await tester.pumpWidget(
        const MaterialApp(
          home: SizedBox(), // placeholder rápido
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: LoginPage(
            // Stream de auth vazia: nunca navega para AppShell
            authChanges: const Stream.empty(),
            // Login pendente para travar em "busy"
            loginImpl: (email, password) async => pending.future,
          ),
        ),
      );

      // Digita credenciais
      await tester.enterText(findByLabelText('E-mail'), 'test@example.com');
      await tester.enterText(findByLabelText('Senha'), 'password123');

      // Clica em Entrar
      await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
      await tester.pump(); // rebuild com _busy = true

      // Deve exibir progress indicator
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Botões desabilitados enquanto _busy = true
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      expect(
        tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
        isNull,
      );

      // Libera o future para não deixar pendente após o teste
      pending.complete();
      await tester.pump(); // sai do busy (não precisamos validar aqui)
    });

    testWidgets('exibe mensagem de erro se o login falhar',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: LoginPage(
            authChanges: const Stream.empty(),
            loginImpl: (email, password) async {
              throw Exception('Simulated login failure');
            },
          ),
        ),
      );

      await tester.enterText(findByLabelText('E-mail'), 'test@example.com');
      await tester.enterText(findByLabelText('Senha'), 'password123');
      await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));

      await tester.pumpAndSettle();

      expect(find.text('Erro de autenticação.'), findsOneWidget);

      expect(find.byType(CircularProgressIndicator), findsNothing);

      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
    });

    testWidgets('exibe erro se os campos estiverem vazios',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: LoginPage(
            authChanges: const Stream.empty(),
            loginImpl: (email, password) async {},
          ),
        ),
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
      await tester.pump();

      expect(find.text('Informe e-mail e senha'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}
