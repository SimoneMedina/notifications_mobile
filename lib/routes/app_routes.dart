import 'package:flutter/material.dart';

import '../views/home_view.dart';
import '../views/login_view.dart';
import '../views/profile_view.dart';

class AppRoutes {
  static const login = '/login';
  static const home = '/home';
  static const profile = '/profile';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LoginView(),
        );
      case home:
        return _routeWithUsername(settings, (username) {
          return HomeView(username: username);
        });
      case profile:
        return _routeWithUsername(settings, (username) {
          return ProfileView(username: username);
        });
      default:
        return _errorRoute(settings, 'Ruta no encontrada: ${settings.name}');
    }
  }

  static Route<void> _routeWithUsername(
    RouteSettings settings,
    Widget Function(String username) builder,
  ) {
    final username = settings.arguments;
    if (username is! String || username.trim().isEmpty) {
      return _errorRoute(
        settings,
        'La ruta ${settings.name} requiere un nombre de usuario.',
      );
    }

    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => builder(username),
    );
  }

  static Route<void> _errorRoute(RouteSettings settings, String message) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Error de navegación')),
        body: Center(child: Text(message)),
      ),
    );
  }
}
