import 'package:flutter/material.dart';

import '../services/appointment_store.dart';
import '../services/notification_services.dart';
import '../widgets/app_menu.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key, required this.username});

  final String username;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _store = AppointmentStore();
  final _name = TextEditingController();
  late Future<List<Appointment>> _appointments;
  DateTime? _date;
  TimeOfDay? _time;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _appointments = _store.load();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: _date != null && !_date!.isBefore(today) ? _date! : today,
      firstDate: today,
      lastDate: DateTime(today.year + 5, today.month, today.day),
      helpText: 'Selecciona la fecha',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );
    if (mounted && date != null) setState(() => _date = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
      helpText: 'Selecciona la hora',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );
    if (mounted && time != null) setState(() => _time = time);
  }

  String _description(DateTime dateTime) {
    final date = MaterialLocalizations.of(context).formatCompactDate(dateTime);
    final time = TimeOfDay.fromDateTime(dateTime).format(context);
    return '$date · $time';
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final date = _date;
    final time = _time;
    if (name.isEmpty || date == null || time == null) {
      _message('Completa el nombre, la fecha y la hora.');
      return;
    }

    final dateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (!dateTime.isAfter(DateTime.now())) {
      _message('Elige una fecha y hora futuras.');
      return;
    }

    final description = '$name · ${_description(dateTime)}';
    setState(() => _saving = true);

    final Appointment appointment;
    try {
      appointment = await _store.add(name, dateTime);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      _message('No se pudo guardar la cita. Intenta de nuevo.');
      return;
    }

    if (mounted) {
      setState(() {
        _name.clear();
        _date = null;
        _time = null;
        _appointments = _store.load();
      });
    }

    final now = DateTime.now();
    final when = appointmentReminderTime(dateTime, now);
    final posted = await NotificationService.showAppointmentCreated(
      id: appointment.id,
      description: description,
    );
    final scheduled = when.isAfter(DateTime.now())
        ? await NotificationService.scheduleAppointmentReminder(
            id: appointment.id,
            when: when,
            description: description,
          )
        : ReminderStatus.unavailable;

    if (!mounted) return;
    setState(() => _saving = false);
    final reminder = switch (scheduled) {
      ReminderStatus.exact =>
        'Recordatorio programado para ${_description(when)}.',
      ReminderStatus.approximate =>
        'Recordatorio aproximado para ${_description(when)}. Android puede retrasarlo.',
      ReminderStatus.unavailable => 'El recordatorio no se pudo programar.',
    };
    final confirmation = posted ? '' : ' El aviso inmediato no se pudo enviar.';
    _message('Cita guardada.$confirmation $reminder');
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Citas')),
      drawer: AppMenu(username: widget.username),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Bienvenido, ${widget.username}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _name,
            enabled: !_saving,
            decoration: const InputDecoration(
              labelText: 'Nombre de la cita',
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _saving ? null : _pickDate,
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  _date == null
                      ? 'Elegir fecha'
                      : localizations.formatCompactDate(_date!),
                ),
              ),
              OutlinedButton.icon(
                onPressed: _saving ? null : _pickTime,
                icon: const Icon(Icons.schedule),
                label: Text(_time?.format(context) ?? 'Elegir hora'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Guardando…' : 'Registrar cita'),
          ),
          const SizedBox(height: 24),
          Text(
            'Citas registradas',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          FutureBuilder<List<Appointment>>(
            future: _appointments,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Text('No se pudo cargar el listado de citas.');
              }
              final appointments = snapshot.data;
              if (appointments == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (appointments.isEmpty) {
                return const Text('Todavía no hay citas.');
              }
              return Column(
                children: [
                  for (final appointment in appointments)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.event),
                      title: Text(appointment.name),
                      subtitle: Text(_description(appointment.dateTime)),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
