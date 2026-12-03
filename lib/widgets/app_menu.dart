import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';

class AppMenu extends StatelessWidget {

  final String username;

  const AppMenu({
    super.key,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {

    return Drawer(

      child: ListView(
        padding: EdgeInsets.zero,

        children: [

          DrawerHeader(
            decoration: const BoxDecoration(
              color: Colors.blue,
            ),

            child: Column(
              children: [

                const Icon(
                  Icons.account_circle,
                  size: 65,
                  color: Colors.white,
                ),

                Text(
                  username,
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Inicio'),

            onTap: () {
              Navigator.pop(context);
            },
          ),

          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Mi perfil'),

            onTap: () {

              Navigator.pop(context);

              Navigator.pushNamed(
                context,
                '/profile',
                arguments: username,
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Cerrar sesión'),

            onTap: () {

              context.read<AuthViewModel>().logout();

              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                    (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}