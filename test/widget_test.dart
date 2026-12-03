
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chronos/views/login_view.dart';

void main() {
  group('Testes da tela de login do Chronos', () {
    testWidgets('Deve exibir os elementos da tela de login', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginView(),
        ),
      );

      expect(find.text('CHRONOS'), findsOneWidget);
      expect(find.text('Bem-vindo de volta'), findsOneWidget);
      expect(find.text('E-mail'), findsOneWidget);
      expect(find.text('Senha'), findsOneWidget);
      expect(find.text('ENTRAR'), findsOneWidget);
      expect(find.text('Esqueci minha senha'), findsOneWidget);
      expect(find.text('Cadastre-se'), findsOneWidget);
    });

    testWidgets('Deve validar e-mail e senha', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginView(),
        ),
      );

      // Tenta entrar sem preencher os campos.
      await tester.tap(find.text('ENTRAR'));
      await tester.pumpAndSettle();

      expect(find.text('Informe seu e-mail.'), findsOneWidget);
      expect(find.text('Informe sua senha.'), findsOneWidget);

      // Informa um e-mail inválido.
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'email-invalido',
      );

      await tester.enterText(
        find.byType(TextFormField).at(1),
        '123456',
      );

      await tester.tap(find.text('ENTRAR'));
      await tester.pumpAndSettle();

      expect(find.text('Informe um e-mail válido.'), findsOneWidget);
    });

    testWidgets('Deve permitir alternar para cadastro', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginView(),
        ),
      );

      // Alterna para cadastro.
      await tester.tap(find.text('Cadastre-se'));
      await tester.pumpAndSettle();

      expect(find.text('Crie sua conta'), findsOneWidget);
      expect(find.text('CRIAR CONTA'), findsOneWidget);
      expect(find.text('Já tenho uma conta.'), findsOneWidget);
      expect(find.text('Fazer login'), findsOneWidget);

      // Retorna para login.
      await tester.tap(find.text('Fazer login'));
      await tester.pumpAndSettle();

      expect(find.text('Bem-vindo de volta'), findsOneWidget);
      expect(find.text('ENTRAR'), findsOneWidget);
    });
  });
}
