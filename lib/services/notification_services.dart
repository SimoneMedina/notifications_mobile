import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

enum ReminderStatus { exact, approximate, unavailable }

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  static bool get _runsOnAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> initialize() async {
    if (!_runsOnAndroid) return;

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    try {
      final initialized = await _plugin.initialize(settings: settings);
      if (initialized == true) {
        await _android?.requestNotificationsPermission();
      }
    } on PlatformException catch (error) {
      debugPrint('Error al configurar las notificaciones: ${error.code}');
    }
  }

  static Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    if (!_runsOnAndroid) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'login',
        'Inicio de sesión',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    try {
      if (await _android?.areNotificationsEnabled() != true) return;
      await _plugin.show(
        id: 0,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } on PlatformException catch (error) {
      debugPrint('Error al mostrar la notificación: ${error.code}');
    }
  }

  static Future<bool> showAppointmentCreated({
    required int id,
    required String description,
  }) => _sendAppointmentNotification(
    () => _plugin.show(
      id: id * 2,
      title: 'Cita registrada',
      body: description,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'appointment_created',
          'Citas registradas',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    ),
  );

  static Future<ReminderStatus> scheduleAppointmentReminder({
    required int id,
    required DateTime when,
    required String description,
  }) async {
    if (!_runsOnAndroid) return ReminderStatus.unavailable;
    var exact = false;
    final scheduled = await _sendAppointmentNotification(() async {
      final android = _android!;
      exact =
          await android.canScheduleExactNotifications() == true ||
          await android.requestExactAlarmsPermission() == true;
      await _plugin.zonedSchedule(
        id: id * 2 + 1,
        title: 'Recordatorio de cita',
        body: description,
        scheduledDate: tz.TZDateTime.from(when, tz.UTC),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'appointment_reminder',
            'Recordatorios de citas',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
    });
    if (!scheduled) return ReminderStatus.unavailable;
    return exact ? ReminderStatus.exact : ReminderStatus.approximate;
  }

  static Future<bool> _sendAppointmentNotification(
    Future<void> Function() send,
  ) async {
    if (!_runsOnAndroid) return false;
    try {
      if (await _android?.areNotificationsEnabled() != true) return false;
      await send();
      return true;
    } on PlatformException catch (error) {
      debugPrint('Error de notificación de cita: ${error.code}');
      return false;
    } on ArgumentError catch (error) {
      debugPrint('Hora de notificación inválida: $error');
      return false;
    }
  }
}
