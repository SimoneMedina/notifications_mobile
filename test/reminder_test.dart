import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pry004_noti_local/services/notification_services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('usa una alarma exacta cuando Android concede el permiso', (
    tester,
  ) async {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    final messenger = tester.binding.defaultBinaryMessenger;
    String? scheduleMode;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'zonedSchedule') {
        scheduleMode =
            call.arguments['platformSpecifics']['scheduleMode'] as String;
      }
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await NotificationService.scheduleAppointmentReminder(
      id: 1,
      when: DateTime.now().add(const Duration(minutes: 2)),
      description: 'Cita de prueba',
    );

    expect(scheduleMode, 'exactAllowWhileIdle');
  }, variant: const TargetPlatformVariant({TargetPlatform.android}));
}
