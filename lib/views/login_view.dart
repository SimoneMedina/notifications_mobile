import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../services/notification_services.dart';
import '../routes/app_routes.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {

  final username = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    username.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final auth = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio de sesión'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(25),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            const Icon(Icons.account_circle, size: 90),

            TextField(
              controller: username,
              decoration: const InputDecoration(
                labelText: 'Usuario',
                prefixIcon: Icon(Icons.person),
              ),
            ),

            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Contraseña',
                prefixIcon: Icon(Icons.lock),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              auth.error,
              style: const TextStyle(color: Colors.red),
            ),

            ElevatedButton(
              onPressed: () async {

                final success = auth.login(
                  username.text.trim(),
                  password.text,
                );

                if (success) {
                  await NotificationService.showNotification(
                    title: 'Inicio de sesión',
                    body: 'Bienvenido, ${username.text.trim()}',
                  );

                  if (!context.mounted) return;

                  Navigator.pushReplacementNamed(
                    context,
                    AppRoutes.home,
                    arguments: username.text.trim(),
                  );
                }
              },

              child: const Text('Ingresar'),
            ),
          ],
        ),
      ),
    );
  }
}