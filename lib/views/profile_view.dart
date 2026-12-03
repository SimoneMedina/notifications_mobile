import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';

class ProfileView extends StatelessWidget {

  final String username;

  const ProfileView({
    super.key,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {

    final auth = context.watch<AuthViewModel>();

    return Scaffold(

      appBar: AppBar(
        title: const Text('Mi perfil'),
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            const Icon(Icons.person, size: 100),

            Text(
              'Usuario: $username',
              style: const TextStyle(fontSize: 20),
            ),

            Text(
              auth.user != null
                  ? 'Sesión activa'
                  : 'Sesión cerrada',
            ),
          ],
        ),
      ),
    );
  }
}