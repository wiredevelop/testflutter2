import 'package:flutter/material.dart';

import 'config/app_config.dart';
import 'services/auth_service.dart';
import 'state/auth_controller.dart';
import 'ui/home_page.dart';
import 'ui/login_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final authController = AuthController(
    AuthService(baseUrl: AppConfig.baseUrl),
  );
  runApp(NomelApp(controller: authController));
}

class NomelApp extends StatefulWidget {
  const NomelApp({super.key, required this.controller});

  final AuthController controller;

  @override
  State<NomelApp> createState() => _NomelAppState();
}

class _NomelAppState extends State<NomelApp> {
  @override
  void initState() {
    super.initState();
    widget.controller.bootstrap();
  }

  @override
  void dispose() {
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Nomel',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
            useMaterial3: true,
          ),
          home: _buildHome(widget.controller),
        );
      },
    );
  }

  Widget _buildHome(AuthController controller) {
    switch (controller.status) {
      case AuthStatus.checking:
        return const _CheckingSessionPage();
      case AuthStatus.unauthenticated:
        return LoginPage(controller: controller);
      case AuthStatus.authenticated:
        return HomePage(controller: controller);
    }
  }
}

class _CheckingSessionPage extends StatelessWidget {
  const _CheckingSessionPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
