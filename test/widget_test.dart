import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nomel/services/auth_service.dart';
import 'package:nomel/state/auth_controller.dart';
import 'package:nomel/ui/login_page.dart';

void main() {
  testWidgets('login page renders required fields', (WidgetTester tester) async {
    final controller = AuthController(AuthService(baseUrl: 'http://localhost'));
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(home: LoginPage(controller: controller)),
    );

    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Iniciar sessao'), findsOneWidget);
  });
}
