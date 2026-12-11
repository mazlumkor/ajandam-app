import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/agenda_item.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(settings: initSettings);

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();

    _initialized = true;
  }

  Future<void> scheduleForItem(AgendaItem item) async {
    if (item.id == null || !item.hasReminder || item.timeText == null) {
      return;
    }

    final parts = item.timeText!.split(':');
    if (parts.length != 2) return;

    final hour = int.tryParse(parts[0]) ?? 9;
    final minute = int.tryParse(parts[1]) ?? 0;

    final targetDateTime = DateTime(
      item.date.year,
      item.date.month,
      item.date.day,
      hour,
      minute,
    ).subtract(Duration(minutes: item.reminderMinutesBefore));

    if (targetDateTime.isBefore(DateTime.now())) {
      return;
    }

    final scheduledTz = tz.TZDateTime.from(targetDateTime, tz.local);

    const androidDetails = AndroidNotificationDetails(
      'ajanda_hatirlatici',
      'Ajanda Hatırlatmaları',
      channelDescription: 'Planlanan görev ve program hatırlatmaları',
      importance: Importance.max,
      priority: Priority.high,
    );

    await _plugin.zonedSchedule(
      id: item.id!,
      title: item.title,
      body: item.note.isNotEmpty
          ? item.note
          : '${item.category} • Saat ${item.timeText}',
      scheduledDate: scheduledTz,
      notificationDetails: const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> cancelForItem(int id) async {
    await _plugin.cancel(id: id);
  }
}