import 'package:flutter/material.dart';

import '../state/auth_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.controller});

  final AuthController controller;

  @override
  Widget build(BuildContext context) {
    final user = controller.user;
    final isLoading = controller.isSubmitting;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nomel'),
        actions: <Widget>[
          IconButton(
            onPressed: isLoading ? null : controller.logout,
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'Sessao ativa',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Text('ID: ${user?.id ?? '-'}'),
              Text('Nome: ${user?.name ?? '-'}'),
              Text('Email: ${user?.email ?? '-'}'),
              Text('Role: ${user?.role ?? '-'}'),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: isLoading ? null : controller.logout,
                icon: const Icon(Icons.logout),
                label: const Text('Terminar sessao'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
