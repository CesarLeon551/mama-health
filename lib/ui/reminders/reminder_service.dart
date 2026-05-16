import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class ReminderService {
  ReminderService._();
  static final _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    // Solicitar permiso en Android 13+
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // ── Programar recordatorio diario ────────────────────────────────────────

  static Future<void> scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    // Si ya pasó hoy, programar para mañana
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'mamahealth_reminders',
          'Recordatorios MamaHealth',
          channelDescription: 'Recordatorios de registro de signos vitales',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime, // repetir diario
    );
  }

  static Future<void> cancelReminder(int id) => _plugin.cancel(id);

  static Future<void> cancelAll() => _plugin.cancelAll();

  // ── IDs fijos por tipo ────────────────────────────────────────────────────

  static const int idGlucoseFasting = 1;
  static const int idGlucosePostMeal = 2;
  static const int idBPMorning = 3;
  static const int idBPEvening = 4;

  static Future<void> scheduleDefaults() async {
    await scheduleDailyReminder(
      id: idGlucoseFasting,
      title: '💉 Glucosa en ayuno',
      body: 'Buenos días. Registra tu glucosa antes de desayunar.',
      hour: 7,
      minute: 0,
    );
    await scheduleDailyReminder(
      id: idBPMorning,
      title: '🫀 Presión arterial — mañana',
      body: 'Recuerda tomar tu presión arterial.',
      hour: 8,
      minute: 0,
    );
    await scheduleDailyReminder(
      id: idBPEvening,
      title: '🫀 Presión arterial — tarde',
      body: 'Hora de tu registro vespertino de presión.',
      hour: 20,
      minute: 0,
    );
  }
}
