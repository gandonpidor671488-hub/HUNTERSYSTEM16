import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Ежедневное напоминание. Работает без интернета.
class Notifier {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static Future<void> init() async {
    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.UTC);
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      await _plugin.initialize(const InitializationSettings(android: android));
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  static Future<bool> requestPermission() async {
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final ok = await android?.requestNotificationsPermission();
      return ok ?? true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> apply(bool enabled, int hour, int minute) async {
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
      if (!enabled) return;
      final now = DateTime.now();
      var when = DateTime(now.year, now.month, now.day, hour, minute);
      if (!when.isAfter(now)) {
        when = DateTime(now.year, now.month, now.day + 1, hour, minute);
      }
      final scheduled = tz.TZDateTime.from(when.toUtc(), tz.UTC);
      await _plugin.zonedSchedule(
        1,
        '[УВЕДОМЛЕНИЕ]',
        'Игрок, Система выдала новое задание. Приступай.',
        scheduled,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_quest',
            'Ежедневные задания',
            channelDescription: 'Напоминания Системы',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {
      // Напоминания — необязательная часть, приложение работает и без них.
    }
  }
}
