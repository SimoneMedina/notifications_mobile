import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'viewmodels/auth_viewmodel.dart';
import 'services/notification_services.dart';
import 'routes/app_routes.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.initialize();

  runApp(

    ChangeNotifierProvider(
      create: (_) => AuthViewModel(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {

  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(

      debugShowCheckedModeBanner: false,

      title: 'Medina Prueba',

      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),

      initialRoute: AppRoutes.login,
      onGenerateInitialRoutes: (routeName) => [
        AppRoutes.generateRoute(RouteSettings(name: routeName)),
      ],

      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}

