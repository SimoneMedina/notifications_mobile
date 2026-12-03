// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pry004_noti_local/main.dart';
import 'package:pry004_noti_local/routes/app_routes.dart';
import 'package:pry004_noti_local/viewmodels/auth_viewmodel.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('valid login opens home even if Android cannot post the alert', (
    tester,
  ) async {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    final messenger = tester.binding.defaultBinaryMessenger;
    var attemptedNotification = false;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'show') {
        attemptedNotification = true;
        throw PlatformException(code: 'notification_error');
      }
      return true;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
    });

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthViewModel(),
        child: const MyApp(),
      ),
    );
    await tester.enterText(find.byType(TextField).at(0), 'admin');
    await tester.enterText(find.byType(TextField).at(1), 'admin');
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();

    expect(attemptedNotification, isTrue);
    expect(find.text('Bienvenido, admin'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.android}));

  testWidgets('starts on the login route', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthViewModel(),
        child: const MyApp(),
      ),
    );

    expect(find.text('Inicio de sesión'), findsOneWidget);
    expect(find.text('Usuario'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('home and profile routes receive the username', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthViewModel(),
        child: MaterialApp(
          onGenerateRoute: AppRoutes.generateRoute,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.home,
                    arguments: 'admin',
                  );
                },
                child: const Text('Open home'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open home'));
    await tester.pumpAndSettle();
    expect(find.text('Bienvenido, admin'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mi perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Usuario: admin'), findsOneWidget);
  });
}
