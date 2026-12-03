import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class Appointment {
  const Appointment(this.id, this.name, this.dateTime);

  final int id;
  final String name;
  final DateTime dateTime;

  factory Appointment.decode(String value) {
    final data = jsonDecode(value) as Map<String, dynamic>;
    return Appointment(
      data['id'] as int,
      data['name'] as String,
      DateTime.parse(data['dateTime'] as String).toLocal(),
    );
  }

  String encode() => jsonEncode({
    'id': id,
    'name': name,
    'dateTime': dateTime.toUtc().toIso8601String(),
  });
}

class AppointmentStore {
  static const _key = 'appointments';

  Future<List<Appointment>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final entries = preferences.getStringList(_key) ?? [];
    return entries.map(Appointment.decode).toList()
      ..sort((first, second) => first.dateTime.compareTo(second.dateTime));
  }

  Future<Appointment> add(String name, DateTime dateTime) async {
    final preferences = await SharedPreferences.getInstance();
    final appointments = await load();
    final maxId = appointments.fold<int>(0, (highest, item) {
      return item.id > highest ? item.id : highest;
    });
    final appointment = Appointment(maxId + 1, name.trim(), dateTime);
    final saved = await preferences.setStringList(_key, [
      ...appointments.map((item) => item.encode()),
      appointment.encode(),
    ]);
    if (!saved) throw StateError('No se pudo guardar la cita.');
    return appointment;
  }
}

DateTime appointmentReminderTime(DateTime appointment, DateTime now) {
  final preferred = appointment.subtract(const Duration(minutes: 15));
  return preferred.isAfter(now)
      ? preferred
      : now.add(appointment.difference(now) ~/ 2);
}
