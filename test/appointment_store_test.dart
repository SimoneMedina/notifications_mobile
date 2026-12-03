import 'package:flutter_test/flutter_test.dart';
import 'package:pry004_noti_local/services/appointment_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('citas persisten y se ordenan por fecha y hora', () async {
    SharedPreferences.setMockInitialValues({});
    final store = AppointmentStore();
    final later = DateTime(2030, 1, 1, 11);
    final earlier = DateTime(2030, 1, 1, 10);

    final first = await store.add('Ana', later);
    final second = await store.add('Luis', earlier);
    final saved = await AppointmentStore().load();

    expect(first.id, isNot(second.id));
    expect(saved.map((item) => item.name), ['Luis', 'Ana']);
    expect(saved.first.dateTime, earlier);
  });

  test('calcula un recordatorio futuro incluso para una cita cercana', () {
    final now = DateTime(2030, 1, 1, 10);
    expect(
      appointmentReminderTime(now.add(const Duration(hours: 1)), now),
      now.add(const Duration(minutes: 45)),
    );
    expect(
      appointmentReminderTime(now.add(const Duration(minutes: 4)), now),
      now.add(const Duration(minutes: 2)),
    );
  });
}
